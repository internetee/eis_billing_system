require 'rails_helper'

RSpec.describe InvoiceInstanceGenerator do
  describe '.create' do
    it 'creates regular unpaid invoice by default' do
      invoice = described_class.create(params: {
        invoice_number: '100',
        custom_field2: 'registry',
        transaction_amount: '10.0'
      })
      expect(invoice).to be_persisted
      expect(invoice.affiliation).to eq('regular')
      expect(invoice.status).to eq('unpaid')
      expect(invoice.initiator).to eq('registry')
      expect(invoice.invoice_number.to_s).to eq('100')
      expect(invoice.description).to eq('reload balance')
      expect(invoice.vat_rate).to be_nil
      expect(invoice.vat_amount).to be_nil
    end

    it 'stores VAT rate and amount' do
      invoice = described_class.create(params: {
        invoice_number: '106', custom_field2: 'business_registry', transaction_amount: '20.00',
        vat_rate: '24.0', vat_amount: '3.88'
      })

      expect(invoice.reload.vat_rate).to eq(BigDecimal('24.0'))
      expect(invoice.vat_amount).to eq(BigDecimal('3.88'))
    end

    it 'stores nil VAT fields when blank' do
      invoice = described_class.create(params: {
        invoice_number: '107', custom_field2: 'registry', transaction_amount: '10.00',
        vat_rate: ' ', vat_amount: ''
      })

      expect(invoice.reload.vat_rate).to be_nil
      expect(invoice.vat_amount).to be_nil
    end

    it 'creates auction_deposit affiliation when provided' do
      invoice = described_class.create(params: {
        invoice_number: '101',
        custom_field2: 'auction',
        transaction_amount: '0.0',
        affiliation: 'auction_deposit',
        custom_field1: 'deposit topup'
      })
      expect(invoice.affiliation).to eq('auction_deposit')
      expect(invoice.status).to eq('paid')
      expect(invoice.description).to eq('deposit topup')
    end

    it 'stores reference number when provided' do
      invoice = described_class.create(params: {
        invoice_number: '102',
        custom_field2: 'business_registry',
        transaction_amount: '20.0',
        reference_number: '1234561'
      })
      expect(invoice.reference_number).to eq('1234561')
    end

    it 'stores nil reference number when blank' do
      invoice = described_class.create(params: {
        invoice_number: '103',
        custom_field2: 'registry',
        transaction_amount: '10.0',
        reference_number: ''
      })
      expect(invoice.reference_number).to be_nil
    end

    it 'does not store the reference number of non business registry invoices' do
      2.times do |i|
        invoice = described_class.create(params: {
          invoice_number: "10#{4 + i}",
          custom_field2: 'registry',
          transaction_amount: '10.0',
          reference_number: '7654321'
        })
        expect(invoice.reference_number).to be_nil
      end
    end
  end
end

require 'rails_helper'

RSpec.describe "InvoiceInstanceGenerator" do
  it_behaves_like 'generate invoice instance'
end