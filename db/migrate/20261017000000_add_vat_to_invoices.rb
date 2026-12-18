class AddVatToInvoices < ActiveRecord::Migration[7.2]
  def change
    add_column :invoices, :vat_rate, :decimal, precision: 5, scale: 2
    add_column :invoices, :vat_amount, :decimal, precision: 10, scale: 2
  end
end
