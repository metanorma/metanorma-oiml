# frozen_string_literal: true

require 'spec_helper'
require 'nokogiri'
require 'tmpdir'
require 'metanorma-standoc'
require 'metanorma/oiml/document'

RSpec.describe 'the OIML copyright text' do
  let(:compiled) do
    copyright = REPO_ROOT.join('lib/metanorma/oiml/copyright.adoc').to_s
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        xml = Asciidoctor.convert("= Document title\n:docfile: test.adoc\n",
                                  backend: :standoc, header_footer: true, safe: :unsafe, to_file: false,
                                  attributes: { 'nodoc' => '', 'boilerplate-authority' => copyright })
        Nokogiri::XML(xml).remove_namespaces!
      end
    end
  end

  it 'links the mail address in the copyright statement' do
    links = compiled.xpath('//copyright-statement//link/@target').map(&:value)
    expect(links).to include('mailto:biml@oiml.org')
  end

  it 'prints no link:mailto: text in the copyright and feedback statements' do
    %w[copyright-statement feedback-statement].each do |name|
      statement = compiled.at_xpath("//boilerplate/#{name}")
      expect(statement.text).to include('E-mail:')
      expect(statement.text).not_to include('link:mailto:')
    end
  end
end
