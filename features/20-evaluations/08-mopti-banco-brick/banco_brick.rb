# frozen_string_literal: true

# Evaluations · 08 · Mopti banco-brick Rake task
#
# Teaches:
# - ruby_llm:eval discovers *_evaluation.rb under app/evals.
# - Evaluation.run.save writes the JSON report the task would print.
# - The task exits unsuccessfully when a case fails; this case passes.

require "json"
require "stringio"
require "tmpdir"
require_relative "../../../support/runtime"

module MoptiBancoBrick
  Result = Struct.new(:report, :printed, :path, keyword_init: true)

  class BrickDesk
    def self.configure = Multivitamin::Runtime.configure(provider: :openai)

    def self.conduct
      # region: require-relative
      # focus: require_relative
      configure
      require_relative "app/evals/mopti_brick_evaluation"
      # endregion: require-relative
      # region: save
      # focus: save
      report = MoptiBrickEvaluation.run
      path = File.join(Dir.mktmpdir("mopti-brick-"), "MoptiBrickEvaluation.json")
      report.save(path)
      # endregion: save

      # region: stringio-new
      # focus: StringIO.new
      output = StringIO.new
      output.puts report
      output.puts "Report: #{path}"
      Result.new(report: report, printed: output.string, path: path)
      # endregion: stringio-new
    end
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "banco_brick") do
    result = MoptiBancoBrick::BrickDesk.conduct
  end
  puts result.printed
  puts "saved=#{result.path}"
end
