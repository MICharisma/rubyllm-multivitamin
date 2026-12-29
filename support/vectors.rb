# frozen_string_literal: true

module Multivitamin
  module Vectors
    module_function

    def cosine(left, right)
      raise ArgumentError, "Embedding widths differ" unless left.length == right.length

      dot = left.zip(right).sum { |left_component, right_component| left_component * right_component }
      left_norm = Math.sqrt(left.sum { |component| component**2 })
      right_norm = Math.sqrt(right.sum { |component| component**2 })
      raise ArgumentError, "Cosine needs two nonzero vectors" if left_norm.zero? || right_norm.zero?

      dot / (left_norm * right_norm)
    end
  end
end
