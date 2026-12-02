require 'test_helper'
require_relative '../../test_helper'

module Banking
  class CashSynchronizationsControllerTest < Ekylibre::Testing::ApplicationControllerTestCase::WithFixtures
    setup_sign_in

    setup do
      @cash = cashes(:cashes_001)
      cash.update(bank_identifier_code: 'TRWIGB22')
    end

    attr_reader :cash

    # Answers of the Nordigen API: the tests never call the real service
    class FakeNordigenService
      INSTITUTION = { 'id' => 'WISE_TRWIGB22', 'name' => 'Wise', 'bic' => 'TRWIGB22', 'transaction_total_days' => '730' }.freeze

      def get_requisition_by_id(_requisition_id)
        nil
      end

      def get_institutions(_country = nil)
        [INSTITUTION]
      end

      def get_institution_by_bic(bic)
        get_institutions.find { |institution| institution['bic'] == bic }
      end

      def get_institution_by_id(id)
        get_institutions.find { |institution| institution['id'] == id }
      end

      def create_requisition(redirect_url:, institution_id:, reference_id:, max_historical_days: 90)
        Ekylibre::Nordigen::Requisition.new('id' => reference_id, 'link' => 'https://ob.nordigen.test/psd2/start/' + institution_id)
      end
    end

    def with_fake_nordigen(&block)
      ::Banking::NordigenService.stub(:instance, FakeNordigenService.new, &block)
    end

    test '#new when params are not provided, return a list of all institution' do
      with_fake_nordigen { get :new, params: {} }
      assert_response :success
      assert JSON.parse(@controller.instance_variable_get(:@list)).count > 0, 'Assigns an institution list'
    end

    test '#new when cash has bank_identifier_code setted' do
      with_fake_nordigen { get :new, params: { cash_id: cash.id } }
      assert_redirected_to build_requisition_banking_cash_synchronization_path(cash_id: cash.id, institution_id: 'WISE_TRWIGB22'), 'Redirects to build requisition'
    end

    test '#build_requisition' do
      institution_id = 'WISE_TRWIGB22'
      with_fake_nordigen { get :build_requisition, params: { cash_id: cash.id, institution_id: institution_id } }
      assert_response :redirect
      assert_not_nil Preference.get("requisition_id_cash_id_#{cash.id}").value, 'Stores the requisition_id in preference'
    end

    test '#perform with requistition' do
      requisition_id = '44305d8a-42fd-4b19-9c2d-c0bae0479cb5'
      Preference.set!("requisition_id_cash_id_#{cash.id}", requisition_id)

      mock = Minitest::Mock.new
      mock.expect(:perform_later, nil, [{ cash_id: cash.id.to_s, requisition_id: requisition_id, user: User.first }])

      ::Banking::FetchUpdateTransactionsJob.stub :perform_later,  ->(arg) { mock.perform_later arg } do
        get :perform, params: { cash_id: cash.id }
      end
      assert_mock mock
      assert_equal 1, flash.keep(:notifications)['success'].count
      assert_redirected_to backend_cash_path(cash), 'Redirects to cash show view'
    end

    test '#perform with account not synchronizable' do
      cash.update(iban: nil)
      get :perform, params: { cash_id: cash.id }
      assert_equal 1, flash.keep(:notifications)['warning'].count
      assert_redirected_to backend_cash_path(cash), 'Redirects to cash show view'
    end

    test '#perform without requisition' do
      get :perform, params: { cash_id: cash.id }
      assert_equal 1, flash.keep(:notifications)['warning'].count
      assert_redirected_to backend_cash_path(cash), 'Redirects to cash show view'
    end
  end
end
