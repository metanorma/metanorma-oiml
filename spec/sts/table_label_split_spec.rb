# frozen_string_literal: true

require_relative '../spec_helper'

require 'metanorma/oiml/document'
require 'metanorma/oiml/sts'

# A legacy presentation table names itself "Table N — title" with no autonum;
# the STS label is the "Table N" part and the caption title is the rest.
# The NBSP processor joins "Table" to its number in every text node, so the
# expected label and any unsplit title carry U+00A0 after "Table".
module TableLabelFixture
  def table_label_source(name)
    <<~XML
      <metanorma>
        <bibdata>
          <title language="en" type="main">T</title>
          <docidentifier>OIML R 1:2025</docidentifier>
          <language>en</language>
        </bibdata>
        <sections>
          <clause id="c1">
            <title>Body</title>
            <table id="tb1">
              <name>#{name}</name>
              <tbody>
                <tr><th>H</th><td>Cell</td></tr>
              </tbody>
            </table>
          </clause>
        </sections>
      </metanorma>
    XML
  end
end

table_name_cases = [
  ['when the source name uses a non-breaking space after Table',
   'Table 2 — Parts of a provision class', 'still splits the label and title',
   ['Table 2', 'Parts of a provision class']],
  ['when the title itself contains an em dash',
   'Table 2 — Parts — of a class', 'splits only at the first separator', ['Table 2', 'Parts — of a class']],
  ['with an annex letter designation',
   'Table B.1 — Mapping of statuses', 'splits the annex label and title', ['Table B.1', 'Mapping of statuses']],
  ['with a lettered designation containing a dotted subnumber',
   'Table D.10 — Register item attributes', 'splits the label and title', ['Table D.10', 'Register item attributes']],
  ['with a dotted number and no spaces around the em dash',
   'Table 1.1—Scope', 'splits the label and title', ['Table 1.1', 'Scope']],
  ['with no spaces around the em dash', 'Table 1—Scope', 'splits the label and title', ['Table 1', 'Scope']],
  ['with an uppercase TABLE keyword', 'TABLE 1 — Scope', 'splits the label and title', ['TABLE 1', 'Scope']],
  ['with a figure dash U+2012 separator', 'Table 1 ‒ Scope', 'splits the label and title', ['Table 1', 'Scope']],
  ['with a minus sign U+2212 separator', 'Table 1 − Scope', 'splits the label and title', ['Table 1', 'Scope']],
  ['with a bare hyphen between two numbers',
   'Table 1-2 Scope', 'keeps the whole name as the title, since it is a range', [nil, 'Table 1-2 Scope']],
  ['with an en dash between two numbers and no spaces',
   'Table 1–2 Scope', 'keeps the whole name as the title, since it is a range', [nil, 'Table 1–2 Scope']],
  ['with a bare hyphen and no spaces before a word',
   'Table 1-Scope', 'keeps the whole name as the title', [nil, 'Table 1-Scope']]
]

RSpec.describe 'table label split' do
  let(:name) { 'Table 2 — Parts of a provision class' }

  include TableLabelFixture

  let(:xml) { table_label_source(name) }
  let(:doc) { Nokogiri::XML(Metanorma::Oiml::Sts.convert(xml)) }
  let(:label) { doc.at('//body//table-wrap/label')&.text }
  let(:title) { doc.at('//body//table-wrap/caption/title')&.text }

  it 'moves the leading table number into <label>' do
    expect(label).to eq('Table 2')
  end

  it 'keeps the remainder of the name as the caption title' do
    expect(title).to eq('Parts of a provision class')
  end

  table_name_cases.each do |description, input, example, expected|
    context description do
      let(:name) { input }

      it example do
        expect([label, title]).to eq(expected)
      end
    end
  end
end
