# frozen_string_literal: true

# Presentation XML compiled from a real OIML AsciiDoc source (term with a
# note and an example; table with a footnote). Guards the paths that the
# hand-written sample.xml never reaches (metanorma-oiml#46).
RSpec.describe 'OIML STS conversion of a compiled document' do
  let(:input) { File.read(FIXTURES_ROOT.join('term_note_table_fn.presentation.xml')) }
  let(:output) { Metanorma::Oiml::Sts.convert(input) }

  it 'converts without raising' do
    expect { output }.not_to raise_error
  end

  it 'keeps a term note with its label before the paragraph (NISO STS order)' do
    pending 'known upstream defect: sts gem serialises <p> before <label> in ' \
            '<non-normative-note>, which the NISO STS XSD rejects; ' \
            'upstream issue to be filed, see PR description'
    expect(output).to match(%r{<non-normative-note>\s*<label>Note:</label>\s*<p[^>]*>A first term note\.</p>})
  end

  it 'prefixes the first paragraph of a term example with its label' do
    expect(output).to match(%r{<p[^>]*>Example: A term example\.</p>})
  end

  it 'keeps the table footnote body inside the cell without repeating its label' do
    pending 'known upstream defect: metanorma-document table transformer prefixes ' \
            'the fn body with its label ("a First table note."); ' \
            'upstream issue to be filed, see PR description'
    expect(output).to match(%r{<fn [^>]*><label>a</label><p>First table note\.</p></fn>})
  end

  # Checks the OIML rules only (Schematron + model rules). It does not
  # validate against the NISO STS XSD, which the note-label defect above
  # still fails.
  it 'passes the OIML rules (not an XSD validity check)' do
    expect(Metanorma::Oiml::Sts.validate(output).errors).to be_empty
  end
end
