require 'rails_helper'

RSpec.describe CircuitBreaker, type: :service do
  let(:breaker) { described_class.new }

  describe '#call_allowed?' do
    context 'when circuit is closed' do
      it 'allows calls' do
        expect(breaker.call_allowed?).to be true
      end
    end

    context 'when circuit is open' do
      before do
        CircuitBreaker::FAILURE_THRESHOLD.times do
          breaker.record_failure
        end
      end

      it 'does not allow calls' do
        expect(breaker.call_allowed?).to be false
      end
    end

    context 'when circuit transitions to half-open' do
      before do
        CircuitBreaker::FAILURE_THRESHOLD.times do
          breaker.record_failure
        end
        allow(Time).to receive(:current).and_return(
          Time.current,
          Time.current + CircuitBreaker::TIMEOUT + 1
        )
      end

      it 'allows calls after timeout' do
        expect(breaker.call_allowed?).to be true
      end
    end
  end

  describe '#record_success' do
    before do
      3.times { breaker.record_failure }
    end

    it 'resets failure count' do
      breaker.record_success
      expect(breaker.call_allowed?).to be true
    end
  end

  describe '#record_failure' do
    it 'increments failure count' do
      expect { breaker.record_failure }.to change { breaker.instance_variable_get(:@failure_count) }.by(1)
    end

    context 'when threshold is reached' do
      before do
        (CircuitBreaker::FAILURE_THRESHOLD - 1).times { breaker.record_failure }
      end

      it 'opens the circuit' do
        breaker.record_failure
        expect(breaker.call_allowed?).to be false
      end
    end
  end
end
