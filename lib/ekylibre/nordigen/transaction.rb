require 'forwardable'

module Ekylibre
  module Nordigen
    class Transaction
      extend Forwardable

      def_delegators :@nordigen_transaction, :bankTransactionCode, :bookingDate, :creditorName, :checkId, :debtorName, :endToEndId,
                     :entryReference, :remittanceInformationUnstructured, :remittanceInformationUnstructuredArray,
                     :transactionAmount, :transactionId, :valueDate, :internalTransactionId

      def initialize(nordigen_transaction)
        @nordigen_transaction = nordigen_transaction
      end

      def id
        @nordigen_transaction[:transactionId]&.to_s
      end

      def internal_id
        @nordigen_transaction[:internalTransactionId]&.to_s
      end

      def bank_transaction_code
        @nordigen_transaction[:bankTransactionCode]&.to_s
      end

      def identifier
        id || transaction_number
      end

      def check_reference
        @nordigen_transaction[:checkId]&.to_s
      end

      def entity_name
        if @nordigen_transaction[:creditorName].present?
          @nordigen_transaction[:creditorName].to_s
        elsif @nordigen_transaction[:debtorName].present?
          @nordigen_transaction[:debtorName].to_s
        else
          nil
        end
      end

      def name
        if @nordigen_transaction[:remittanceInformationUnstructuredArray]&.any?
          @nordigen_transaction[:remittanceInformationUnstructuredArray].first
        else
          @nordigen_transaction[:remittanceInformationUnstructured]
        end
      end

      def memo
        @nordigen_transaction[:remittanceInformationUnstructuredArray]&.join(', ')
      end

      def balance
        @nordigen_transaction[:transactionAmount][:amount].to_f
      end

      def transaction_number
        @nordigen_transaction[:entryReference]&.to_s
      end

      def transfered_on
        Date.parse(@nordigen_transaction[:valueDate] || @nordigen_transaction[:bookingDate])
      end

      def initiated_on
        Date.parse(@nordigen_transaction[:bookingDate])
      end
    end
  end
end
