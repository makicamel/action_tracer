## 0.2.8

* Fix a bug where filter methods were redefined, which broke keyword arguments, `Method#parameters` and private visibility. ([#8](https://github.com/makicamel/action_tracer/pull/8) by [@zzak](https://github.com/zzak))
* Fix a bug where calling a filter method directly was logged as "APPLIED". ([#8](https://github.com/makicamel/action_tracer/pull/8) by [@zzak](https://github.com/zzak))
* Trace Proc filters again. They are logged as "APPLIED" or "NO_APPLIED" instead of "NOT_TRACED". ([#8](https://github.com/makicamel/action_tracer/pull/8) by [@zzak](https://github.com/zzak))

## 0.2.7

* Fix a bug where the execution result was always "NOT_APPLIED".
* Modify to always set Proc to "NOT_TRACED".

## 0.2.6

* Fix bug when actions aren't defined in the controller.

## 0.2.5

* Be able to inject logger.
* Fix around_action ordering bug.
* Be able to omit source_location path.

## 0.2.4

* Fix bug for Rails7.x support.

## 0.2.3

* Deal with Rails7.x.

## 0.2.2

* Log filters even when controllers raise error.

## 0.2.1

* Fix not to raise error when controllers does not have action definitions.

## 0.2.0

* Stop using TracePoint and just override ActiveSupport::Callbacks::CallTemplate
We don't necessary passing environment variable anymore!
