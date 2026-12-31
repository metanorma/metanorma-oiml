# frozen_string_literal: true

# Delegates to the shared engine (metanorma-document 0.5.15, Metanorma::Document::Sts)
# per metanorma-iso#1760 / metanorma-document#165.

module Metanorma
  module Oiml
    module Sts
      module Transformer
        class TableTransformer < Metanorma::Document::Sts::Transformer::TableTransformer
          private

          # A note or example directly in a cell is the cell's typed
          # note/example member (cell_notes), emitted as
          # <non-normative-note> / <non-normative-example>; walking it as
          # cell content too would append its text to the cell.
          def walk_cell_node(cell, node, &)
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
