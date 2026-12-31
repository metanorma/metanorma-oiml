# frozen_string_literal: true

# Delegates to the shared engine (metanorma-document 0.5.15, Metanorma::Document::Sts)
# per metanorma-iso#1760 / metanorma-document#165.

module Metanorma
  module Oiml
    module Sts
      module Transformer
        class ParagraphTransformer < Metanorma::Document::Sts::Transformer::ParagraphTransformer
          private

          # A note or example nested in a paragraph is also that paragraph's
          # typed block sibling (ParagraphBlock#note / #example), dispatched
          # by the block dispatcher as <non-normative-note> /
          # <non-normative-example>. Walking it as paragraph content as well
          # appends its text to the paragraph.
          def walk_node(node, &)
            return if block_sibling?(node)

            super
          end

          def block_sibling?(node)
            node.is_a?(Metanorma::Document::Components::Blocks::NoteBlock) ||
              node.is_a?(Metanorma::Document::Components::AncillaryBlocks::ExampleBlock)
          end
        end
      end
    end
  end
end
