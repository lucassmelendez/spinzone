// Always-visible notice: this storefront is a portfolio demo, not a real shop.
export default function DemoBanner() {
  return (
    <div
      role="note"
      className="bg-amber-400 px-4 py-2 text-center text-sm font-medium text-gray-900"
    >
      <strong>Sitio de demostración.</strong> Los productos, precios y pedidos son de ejemplo y los
      pagos usan el ambiente de pruebas de Webpay: no se realizan cobros ni envíos reales.
    </div>
  );
}
