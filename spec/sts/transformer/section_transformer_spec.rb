# frozen_string_literal: true

RSpec.describe Metanorma::Oiml::Sts::Transformer::SectionTransformer do
  it 'renders typed AsciiMath tokens as visible text in a section title' do
    token = Metanorma::Document::Components::Inline::AsciimathElement
    stem = Metanorma::Document::Components::Inline::StemInlineElement.new(
      asciimath: [token.new(text: 'D_('), token.new(text: '"min")')]
    )

    expect(described_class.new(nil).send(:stem_visible_text, stem)).to eq(' D min ')
  end
end
