import os
import re
from functools import lru_cache
from types import SimpleNamespace

from dotenv import load_dotenv
from psycopg import sql
from psycopg.rows import dict_row
from psycopg.types.json import Jsonb
from psycopg_pool import ConnectionPool

load_dotenv()

DATABASE_URL = os.getenv("DATABASE_URL")

_IDENTIFIER = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
# Embedded relation such as "cliente(*)": joined through id_<relation>.
_EMBED = re.compile(r"^(?P<table>[A-Za-z_][A-Za-z0-9_]*)\(\*\)$")


def _ident(name: str) -> sql.Identifier:
    if not _IDENTIFIER.match(name):
        raise ValueError(f"Identificador SQL inválido: {name}")
    return sql.Identifier(name)


def _param(value):
    # dict / list values belong to jsonb columns.
    if isinstance(value, (dict, list)):
        return Jsonb(value)
    return value


class QueryBuilder:
    """
    Pequeño constructor de consultas sobre PostgreSQL. Implementa solo el
    subconjunto encadenable que usan los routers (select / insert / update /
    delete / eq) y devuelve un objeto con el atributo `data`.
    """

    def __init__(self, pool: ConnectionPool, table: str):
        self._pool = pool
        self._table = table
        self._action = "select"
        self._columns = "*"
        self._payload = None
        self._filters = []

    def select(self, columns: str = "*"):
        self._action = "select"
        self._columns = columns
        return self

    def insert(self, rows):
        self._action = "insert"
        self._payload = rows if isinstance(rows, list) else [rows]
        return self

    def update(self, values: dict):
        self._action = "update"
        self._payload = values
        return self

    def delete(self):
        self._action = "delete"
        return self

    def eq(self, column: str, value):
        self._filters.append((column, value))
        return self

    def _where(self):
        if not self._filters:
            return sql.SQL(""), []
        conditions = [
            sql.SQL("{} = %s").format(_ident(column)) for column, _ in self._filters
        ]
        params = [_param(value) for _, value in self._filters]
        return sql.SQL(" WHERE ") + sql.SQL(" AND ").join(conditions), params

    def _build_select(self):
        where, params = self._where()
        table = _ident(self._table)
        parts = [part.strip() for part in re.split(r",\s*(?![^()]*\))", self._columns)]

        columns = []
        joins = []
        for part in parts:
            embed = _EMBED.match(part)
            if embed:
                related = embed.group("table")
                joins.append(
                    sql.SQL(
                        " LEFT JOIN {rel} ON {rel}.{fk} = {tbl}.{fk}"
                    ).format(rel=_ident(related), fk=_ident(f"id_{related}"), tbl=table)
                )
                columns.append(
                    sql.SQL("to_jsonb({rel}.*) AS {rel}").format(rel=_ident(related))
                )
            elif part == "*":
                columns.append(sql.SQL("{}.*").format(table))
            else:
                columns.append(sql.SQL("{}.{}").format(table, _ident(part)))

        # Qualify filter columns with the base table when joins are present.
        if joins and self._filters:
            conditions = [
                sql.SQL("{}.{} = %s").format(table, _ident(column))
                for column, _ in self._filters
            ]
            where = sql.SQL(" WHERE ") + sql.SQL(" AND ").join(conditions)

        query = (
            sql.SQL("SELECT ")
            + sql.SQL(", ").join(columns)
            + sql.SQL(" FROM ")
            + table
            + sql.SQL("").join(joins)
            + where
        )
        return query, params

    def _build(self):
        table = _ident(self._table)

        if self._action == "select":
            return self._build_select()

        if self._action == "insert":
            columns = list(self._payload[0].keys())
            params = []
            row_templates = []
            for row in self._payload:
                row_templates.append(
                    sql.SQL("({})").format(sql.SQL(", ").join(sql.Placeholder() * len(columns)))
                )
                params.extend(_param(row[column]) for column in columns)
            query = (
                sql.SQL("INSERT INTO {} ({}) VALUES ").format(
                    table, sql.SQL(", ").join(_ident(c) for c in columns)
                )
                + sql.SQL(", ").join(row_templates)
                + sql.SQL(" RETURNING *")
            )
            return query, params

        where, where_params = self._where()

        if self._action == "update":
            values = dict(self._payload)
            if not values:
                raise ValueError("update() requiere al menos una columna")
            assignments = sql.SQL(", ").join(
                sql.SQL("{} = %s").format(_ident(column)) for column in values
            )
            params = [_param(value) for value in values.values()] + where_params
            query = sql.SQL("UPDATE {} SET ").format(table) + assignments + where + sql.SQL(" RETURNING *")
            return query, params

        query = sql.SQL("DELETE FROM {}").format(table) + where + sql.SQL(" RETURNING *")
        return query, where_params

    def execute(self):
        query, params = self._build()
        with self._pool.connection() as conn:
            with conn.cursor(row_factory=dict_row) as cur:
                cur.execute(query, params)
                rows = cur.fetchall()
        return SimpleNamespace(data=rows, error=None)


class Database:
    def __init__(self, pool: ConnectionPool):
        self._pool = pool

    def table(self, name: str) -> QueryBuilder:
        return QueryBuilder(self._pool, name)


@lru_cache(maxsize=1)
def get_conexion() -> Database:
    """
    Devuelve el acceso a PostgreSQL (un pool de conexiones compartido).
    """
    if not DATABASE_URL:
        raise ValueError(
            "La variable de entorno DATABASE_URL debe estar configurada. "
            "Por favor, verifica tu archivo .env o docker-compose.yml."
        )

    pool = ConnectionPool(DATABASE_URL, min_size=1, max_size=10, open=True)
    return Database(pool)
