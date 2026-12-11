# frozen_string_literal: true

require 'spec_helper'

# A non-main Ractor may only read shareable values: these examples fail with
# Ractor::IsolationError as soon as the bundled catalog stops being one.
# JRuby and TruffleRuby have no Ractor at all; Ractor#value, which the examples
# running code inside a Ractor rely on, came with Ruby 4.0.
ractor_value = defined?(Ractor) && Ractor.method_defined?(:value)

RSpec.describe 'Ractor compatibility', if: defined?(Ractor) do # rubocop:disable RSpec/DescribeClass
  around do |example|
    experimental = Warning[:experimental]
    Warning[:experimental] = false
    example.run
  ensure
    Warning[:experimental] = experimental
  end

  it 'exposes a shareable version string' do
    expect(Ractor.shareable?(Icinga2::API::VERSION::STRING)).to be(true)
  end

  it 'shares the bundled catalog' do
    expect(Ractor.shareable?(Icinga2::API::TypeCatalog.default)).to be(true)
  end

  it 'reads the bundled catalog inside a non-main Ractor', if: ractor_value do
    endpoint = Ractor.new { Icinga2::API::TypeCatalog.default.fetch(:host).endpoint }.value

    expect(endpoint).to eq('hosts')
  end
end
