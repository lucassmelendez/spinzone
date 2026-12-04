const { Pool, types } = require('pg');
require('dotenv').config();

// Keep the same JSON shapes the API had before: dates as 'YYYY-MM-DD'
// strings and 64-bit integers / numerics as JS numbers.
types.setTypeParser(1082, (value) => value);
types.setTypeParser(20, (value) => parseInt(value, 10));
types.setTypeParser(1700, (value) => parseFloat(value));

if (!process.env.DATABASE_URL) {
  console.error('Error: la variable de entorno DATABASE_URL es requerida');
  process.exit(1);
}

const pool = new Pool({ connectionString: process.env.DATABASE_URL });

const IDENTIFIER = /^[A-Za-z_][A-Za-z0-9_]*$/;

function ident(name) {
  if (!IDENTIFIER.test(name)) {
    throw new Error(`Invalid SQL identifier: ${name}`);
  }
  return `"${name}"`;
}

// Objects and arrays are stored as JSON (jsonb columns); pg would otherwise
// serialize JS arrays as Postgres array literals.
function toParam(value) {
  if (value === undefined) return null;
  if (value !== null && typeof value === 'object' && !(value instanceof Date)) {
    return JSON.stringify(value);
  }
  return value;
}

const OR_OPERATORS = { eq: '=', neq: '<>', ilike: 'ILIKE', like: 'LIKE' };

/**
 * Small query builder over a pg Pool. It implements only the subset of the
 * chainable API the controllers use (select / insert / update / delete / eq /
 * or / single) and resolves to `{ data, error }`.
 */
class QueryBuilder {
  constructor(table) {
    this.table = ident(table);
    this.action = 'select';
    this.columns = '*';
    this.payload = null;
    this.filters = [];
    this.returning = false;
    this.expectSingle = false;
  }

  select(columns = '*') {
    if (this.action === 'select') {
      this.columns = columns;
    } else {
      this.returning = true;
    }
    return this;
  }

  insert(rows) {
    this.action = 'insert';
    this.payload = Array.isArray(rows) ? rows : [rows];
    return this;
  }

  update(values) {
    this.action = 'update';
    this.payload = values;
    return this;
  }

  delete() {
    this.action = 'delete';
    return this;
  }

  eq(column, value) {
    this.filters.push({ type: 'eq', column, value });
    return this;
  }

  // Accepts "col.op.value,col.op.value" and joins the conditions with OR.
  or(expression) {
    const conditions = expression.split(',').map((part) => {
      const [column, operator, ...rest] = part.split('.');
      if (!OR_OPERATORS[operator]) {
        throw new Error(`Unsupported operator in or(): ${operator}`);
      }
      return { column, operator, value: rest.join('.') };
    });
    this.filters.push({ type: 'or', conditions });
    return this;
  }

  single() {
    this.expectSingle = true;
    return this;
  }

  build() {
    const params = [];
    const bind = (value) => {
      params.push(toParam(value));
      return `$${params.length}`;
    };

    const where = this.filters
      .map((filter) => {
        if (filter.type === 'eq') {
          return `${ident(filter.column)} = ${bind(filter.value)}`;
        }
        const parts = filter.conditions.map(
          (c) => `${ident(c.column)} ${OR_OPERATORS[c.operator]} ${bind(c.value)}`,
        );
        return `(${parts.join(' OR ')})`;
      })
      .join(' AND ');
    const whereSql = where ? ` WHERE ${where}` : '';
    const returningSql = this.returning ? ' RETURNING *' : '';

    if (this.action === 'select') {
      const cols =
        this.columns.trim() === '*'
          ? '*'
          : this.columns.split(',').map((c) => ident(c.trim())).join(', ');
      return { text: `SELECT ${cols} FROM ${this.table}${whereSql}`, params };
    }

    if (this.action === 'insert') {
      const columns = Object.keys(this.payload[0]);
      const rows = this.payload.map(
        (row) => `(${columns.map((column) => bind(row[column])).join(', ')})`,
      );
      return {
        text: `INSERT INTO ${this.table} (${columns.map(ident).join(', ')}) VALUES ${rows.join(', ')}${returningSql}`,
        params,
      };
    }

    if (this.action === 'update') {
      const sets = Object.entries(this.payload)
        .filter(([, value]) => value !== undefined)
        .map(([column, value]) => `${ident(column)} = ${bind(value)}`);
      if (sets.length === 0) {
        throw new Error('update() requires at least one column');
      }
      return {
        text: `UPDATE ${this.table} SET ${sets.join(', ')}${whereSql}${returningSql}`,
        params,
      };
    }

    return { text: `DELETE FROM ${this.table}${whereSql}${returningSql}`, params };
  }

  async execute() {
    try {
      const { text, params } = this.build();
      const result = await pool.query(text, params);
      const returnsRows = this.action === 'select' || this.returning;

      if (this.expectSingle) {
        if (result.rows.length !== 1) {
          return {
            data: null,
            error: { code: 'PGRST116', message: `Expected 1 row, got ${result.rows.length}` },
          };
        }
        return { data: result.rows[0], error: null };
      }

      return { data: returnsRows ? result.rows : null, error: null };
    } catch (error) {
      return { data: null, error: { code: error.code, message: error.message } };
    }
  }

  then(resolve, reject) {
    return this.execute().then(resolve, reject);
  }
}

module.exports = {
  from: (table) => new QueryBuilder(table),
  pool,
};
