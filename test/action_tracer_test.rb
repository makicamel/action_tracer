# frozen_string_literal: true

require_relative 'test_helper'

class ActionTracerTest < ActionDispatch::IntegrationTest
  include MinitestHelper
  setup { File.write action_tracer_path, '' }

  test 'filters are in order' do
    get '/orders'
    assert_equal filters, [
      :before_1st, ActionTracer::APPLIED[true],
      :around_1st, ActionTracer::APPLIED[true],
      :before_2nd, ActionTracer::APPLIED[true],
      :around_2nd, ActionTracer::APPLIED[true],
      :index, ActionTracer::APPLIED[:action],
      :around_2nd, ActionTracer::APPLIED[true],
      :after_2nd, ActionTracer::APPLIED[true],
      :after_1st, ActionTracer::APPLIED[true],
      :around_1st, ActionTracer::APPLIED[true],
    ]
  end

  test 'excluded filter\'s status is NO_APPLIED' do
    get '/conditions'
    assert_equal filters, [
      :excluded, ActionTracer::APPLIED[false],
      :index, ActionTracer::APPLIED[:action],
    ]
  end

  test 'an undefined action log is output' do
    get '/undefined_methods'
    assert_equal filters, [
      :before, ActionTracer::APPLIED[true],
      :index, ActionTracer::APPLIED[:action],
    ]
  end

  test 'not called filter\'s status is NO_APPLIED' do
    get '/halts'
    assert_equal filters, [
      :halt_filter, ActionTracer::APPLIED[true],
      :not_called, ActionTracer::APPLIED[false],
      :index, ActionTracer::APPLIED[:action]
    ]
  end

  test 'to return filters even when redirected before action is called' do
    get '/redirects'
    assert_equal filters, [
      :redirect, ActionTracer::APPLIED[true],
      :index, ActionTracer::APPLIED[:action],
      :not_called, ActionTracer::APPLIED[false]
    ]
  end

  test 'proc filter status is APPLIED' do
    get '/procs'
    assert_equal filters, [
      :Proc, ActionTracer::APPLIED[true],
      :index, ActionTracer::APPLIED[:action],
    ]
  end

  test 'to return filters even when action raise error' do
    get '/exceptions'
    assert_equal filters, [
      :before, ActionTracer::APPLIED[true],
      :index, ActionTracer::APPLIED[:action]
    ]
  end

  test 'source_location points to user code instead of action_tracer' do
    get '/orders'
    source_locations.each do |method_name, path|
      assert_match 'test/fake_app.rb', path
    end
  end

  test 'filter methods keep their signature and visibility' do
    get '/keywords'
    method = KeywordsController.instance_method(:keyword_filter)
    assert_equal [[:key, :value]], method.parameters
    assert KeywordsController.private_method_defined?(:keyword_filter)
    assert_equal filters, [
      :keyword_filter, ActionTracer::APPLIED[true],
      :index, ActionTracer::APPLIED[:action],
    ]
  end

  test 'calling a filter method directly passes keywords and is not counted as applied' do
    get '/keywords/direct'
    assert_response :success
    assert_equal 'direct', response.parsed_body['received']
    assert_equal filters, [
      :keyword_filter, ActionTracer::APPLIED[false],
      :direct, ActionTracer::APPLIED[:action],
    ]
  end
end
