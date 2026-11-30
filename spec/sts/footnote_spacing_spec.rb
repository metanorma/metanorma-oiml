# frozen_string_literal: true

RSpec.describe 'STS footnote spacing' do
  it 'separates the label from the first paragraph and leaves later paragraphs unlabelled' do
    output = Metanorma::Oiml::Sts.convert(<<~XML)
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation" flavor="oiml">
        <bibdata type="standard">
          <title language="en" type="main">Footnote sample</title>
          <docidentifier primary="true" type="OIML">OIML R 1</docidentifier>
          <language>en</language>
        </bibdata>
        <sections>
          <clause id="scope" obligation="normative">
            <title>Scope</title>
            <p>Text<fn id="footnote" reference="1"><p>First paragraph.</p><p>Second paragraph.</p></fn></p>
          </clause>
        </sections>
      </metanorma>
    XML

    expect(output).to include('<label>1</label><p>1) First paragraph.</p><p>Second paragraph.</p>')
  end
end
