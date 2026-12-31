# frozen_string_literal: true

require "active_support/callbacks"

module ActionTracer
  module MonkeyPatches
    module ActiveSupport
      module Callbacks
        # Records a filter as applied when Rails runs it as a callback.
        #
        # Rails turns every callback into a CallTemplate and runs it through
        # CallTemplate#make_lambda (before/after) or CallTemplate#expand (around).
        # We tag the template of each controller callback here, so the
        # controller's own methods are left alone: their parameters, visibility
        # and keyword arguments stay as they are, and calling a filter method
        # directly does not count as the filter being applied.
        #
        # Since Rails 7.2, Callback#initialize builds the lambda right away
        # (rails/rails#49728), so this hook must be in place before controllers
        # declare their callbacks. It is installed when action_tracer is
        # required, not in an on_load hook.
        module CallTemplateBuild
          def build(filter, callback)
            template = super
            # CallTemplate.build is also used for if:/unless: conditions.
            # Only tag the template of the callback itself.
            if filter.equal?(ActionTracer::MonkeyPatches::ActiveSupport::Callbacks.raw_filter(callback))
              template.extend(TracedCallTemplate)
              template.action_tracer_filter = filter
            end
            template
          end
        end

        module TracedCallTemplate
          attr_accessor :action_tracer_filter

          def make_lambda
            filter = action_tracer_filter
            user_callback = super
            lambda do |target, value, &block|
              ActionTracer.record(target, filter)
              user_callback.call(target, value, &block)
            end
          end

          def expand(target, value, block)
            ActionTracer.record(target, action_tracer_filter)
            super
          end
        end

        def self.raw_filter(callback)
          callback.respond_to?(:raw_filter) ? callback.raw_filter : callback.filter
        end
      end
    end
  end
end

::ActiveSupport::Callbacks::CallTemplate.singleton_class.prepend(
  ActionTracer::MonkeyPatches::ActiveSupport::Callbacks::CallTemplateBuild
)
