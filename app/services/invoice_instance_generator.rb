class InvoiceInstanceGenerator
  AUCTION_DEPOSIT = 'auction_deposit'.freeze
  REGULAR = 'regular'.freeze

  def self.create(params:)
    description = if params[:reserved_domain_names].present?
                    "Reserved domain names: #{params[:reserved_domain_names].join(', ')}; User unique id: #{params[:custom_field1]}"
                  else
                    params.fetch(:custom_field1, 'reload balance').to_s
                  end

    Invoice.create!(invoice_number: params[:invoice_number].to_s,
                    initiator: params[:custom_field2].to_s,
                    transaction_amount: params[:transaction_amount].to_s,
                    vat_rate: params[:vat_rate].presence,
                    vat_amount: params[:vat_amount].presence,
                    description:,
                    due_date: LinkpayExpiry.parse_date(params[:due_date]),
                    reference_number: invoice_reference_number(params),
                    affiliation: params.fetch(:affiliation, REGULAR).to_s == AUCTION_DEPOSIT ? 1 : 0,
                    status: params[:transaction_amount].to_s == '0.0' ? :paid : :unpaid)
  end

  # Only business registry reservation invoices have a per-invoice reference number
  # (used to match bank transfers). Registry, auction and EEID send the payer's
  # reference number, which repeats on every invoice of that payer.
  def self.invoice_reference_number(params)
    return unless params[:custom_field2].to_s == Invoice::BUSINESS_REGISTRY

    params[:reference_number].presence
  end
end
