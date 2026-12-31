# frozen_string_literal: true

module ActionTracer
  class Error < StandardError; end

  class << self
    def log(controller)
      Thread.current[:action_tracer_controller] = controller
      yield
    ensure
      Thread.current[:action_tracer_controller] = nil
      Filters.build(controller).print
      applied_filters.clear
      ActionTracer.logger.info ""
    end

    # Filters applied during the current request. Fiber-local, so concurrent
    # requests do not mix their filters.
    def applied_filters
      Thread.current[:action_tracer_applied_filters] ||= []
    end

    def record(target, filter)
      applied_filters << filter if Thread.current[:action_tracer_controller].equal?(target)
    end
  end
end
