# frozen_string_literal: true

require "metanorma-iso"
require "yaml"

module Metanorma
  module Oiml
    module Document
      # The OIML document builder: OIML is an ISO-family flavor, so the
      # section structure is the ISO sections vocabulary (with the OIML
      # source conventions) and the bibliographic record is built by the
      # OIML bibliographic data builder.
      class Builder < ::Metanorma::Iso::Document::Builder
        autoload :Bibdata, "#{__dir__}/builder/bibdata"

        private

        # The bibliographic record with the OIML publisher organization.
        def bibliography_data(_document)
          raise ArgumentError,
                "The OIML document model needs the flavor converter" unless @converter

          Bibdata.build(@node, converter: @converter)
        end

        # ---- OIML source conventions ------------------------------------

        # OIML sources declare a section's heading type with the `heading`
        # block attribute (`[heading=terms and definitions]`); the legacy
        # sectiontype reads it before the authored title. Ceradoc keeps
        # surrounding quotes in block attribute values, so strip them.
        def clause_type(node)
          heading = heading_attribute(node)
          if heading
            type = ::Metanorma::Document::ClauseTypes.default.type_for(
              heading, language: document_language
            )
            return type if type
          end
          super
        end

        def heading_attribute(node)
          value = attribute_value(node, "heading")
          return if value.nil?

          value = value.to_s.strip.sub(/\A"(.*)"\z/m, '\1').strip
          value.empty? ? nil : value
        end

        # A section headed by the `heading` attribute is a terms or
        # definitions element wherever it appears (OIML places them inside
        # ordinary clauses as well as at section level).
        def add_section_content(section, node)
          Array(node.children).each_with_index do |child, index|
            next if comment?(child)

            if child.is_a?(CORE::BibliographyEntry) &&
                section.is_a?(
                  ::Metanorma::Standoc::Document::Sections::StandardReferencesSection,
                )
              append(section, "bibitem", resolve_entry(child))
            elsif child.is_a?(CORE::Bibliography)
              add_references(@root, child,
                             normative: normative_references?(child))
            elsif child.is_a?(CORE::SectionElement)
              add_child_section(section, child)
            else
              block(section, child, "document/#{section.id}/#{index}")
            end
          end
        end

        def add_child_section(section, child)
          type = clause_type(child)
          case type&.type
          when "terms"
            add_terms_into(section, child)
          when "definitions"
            append(section, "definitions",
                   build_definitions_section(child, type.variant))
          else
            append(section, "clause", build_clause(child))
          end
        end

        def add_terms(root, node)
          @terms_root_section ||= node
          add_terms_into(root.sections, node)
        end

        # An OIML foreword may be authored as subclauses (a foreword "by
        # the OIML" followed by one "by the author"): each nested section is
        # a subclause of the foreword, in source order, as the legacy
        # foreword_parse builds them.
        def add_foreword(root, nodes)
          foreword = ISO::Sections::IsoForewordSection.new
          foreword.id = "_#{Metanorma::Utils.random_uuid}"
          foreword.obligation = "informative"
          foreword.title = title_element("Foreword")
          Array(nodes).each_with_index do |node, index|
            at = "document/foreword/#{index}"
            if node.is_a?(CORE::SectionElement)
              append(foreword, "clause", build_clause(node, obligation: "informative"))
            else
              block(foreword, node, at)
            end
          end
          append(root.preface, "foreword", foreword)
        end

        def add_terms_into(container, node)
          register_term_designations(node)
          terms = build_terms(node)
          if Array(terms.terms).any? && Array(terms.term).empty?
            append(container, "clause", terms_to_clause(terms))
          else
            append(container, "terms", terms)
          end
        end

        # The legacy section_names cleanup renames a document's leading
        # terms section (one holding term entries only) to the canonical
        # terms label.
        def build_terms(node)
          terms = super
          rename_terms_title(terms) if node.equal?(@terms_root_section)
          terms
        end

        def rename_terms_title(terms)
          return unless Array(terms.terms).empty? &&
            Array(terms.definitions).empty?

          label = document_label("termsdef", document_language)
          return if label.nil? || label.empty?

          terms.title = title_element(label)
        end

        # A term entry keeps its authored anchor; an unauthored one gets the
        # generated "term-<designation>" anchor.
        def term_anchor(node)
          authored_anchor(node) || super
        end

        # A term entry may hold nested term entries as subclauses (OIML
        # terminology groups a family of terms under its parent term): the
        # nested entries are registered with the rest of the section and
        # built as nested <term> elements.
        def collect_term_entries(node, entries)
          Array(node.children).each do |child|
            next unless child.is_a?(CORE::SectionElement)

            if term_entry?(child)
              entries << term_entry_info(child)
            end
            collect_term_entries(child, entries)
          end
        end

        def build_term(node)
          term = super
          nested_term_entries(node).each do |child|
            append(term, "term", build_term(child))
          end
          term
        end

        def nested_term_entries(node)
          Array(node.children).select do |child|
            child.is_a?(CORE::SectionElement) && term_entry?(child)
          end
        end

        # The term entry's concept: its nested term subclauses are built as
        # nested terms by build_term, so they are skipped here.
        def build_term_concept(node)
          designations = [["preferred", node.title.to_s]]
          domain = nil
          verbal = nil
          notes = []
          examples = []
          sources = []
          Array(node.children).each_with_index do |child, index|
            next if comment?(child)
            next if child.is_a?(CORE::SectionElement)

            at = "document/term/#{index}"
            if term_note?(child)
              notes << build_termnote(child, at)
            elsif term_example?(child)
              examples << build_termexample(child, at)
            elsif term_source?(child)
              sources << term_concept_source(child, at)
            elsif child.is_a?(CORE::ParagraphBlock)
              macros = term_designation_macros(child)
              if macros.empty?
                verbal ||= new_verbal_definition
                append(verbal, "p", paragraph(child, "#{at}/p", authored: false))
              else
                macros.each do |macro, name|
                  if macro == "domain"
                    domain = name
                  elsif Terminology::DESIGNATION_STATUSES.key?(macro)
                    designations << [Terminology::DESIGNATION_STATUSES[macro], name]
                  end
                end
              end
            elsif definition_block?(child)
              verbal ||= new_verbal_definition
              block(verbal, child, at)
            else
              unsupported(child, at, "term entry block")
            end
          end
          Terminology.concept(
            anchor: term_anchor(node),
            designations: designations,
            domain: domain,
            definition: verbal,
            notes: notes,
            examples: examples,
            sources: sources,
            language: @node&.attr("language") || "en",
          )
        end

        # An example block inside a term entry is the term's example: the
        # legacy `term_example` converter emits <termexample> wrapping the
        # block content (a paragraph or blocks), not <example>.
        def term_example?(node)
          node.is_a?(CORE::ExampleBlock)
        end

        def build_termexample(node, path)
          example = ::Metanorma::Iso::Document::Terms::TermExample.new(
            id: id(node, path),
          )
          inlines, blocks = Array(node.children)
            .partition { |child| inline_child?(child) }
          unless inlines.empty?
            append(example, "p", paragraph(node, "#{path}/p", authored: false,
                                                         children: inlines))
          end
          blocks.each_with_index { |child, index| block(example, child, "#{path}/#{index}") }
          example
        end

        # A term source's locality may be given as a citation argument
        # (`<<ISO_IEC_17000,clause="7.7">>`) rather than as the reference's
        # display text; read the argument when the display text gave none.
        def term_concept_source(paragraph, path)
          source = super
          reference = Array(paragraph.children)
            .reject { |child| whitespace_text?(child) }.first
          return source unless reference.is_a?(CORE::CrossReferenceElement)
          return source if source.origin&.locality

          arg = Array(reference.reference_args).find do |entry|
            LOCALITY_TYPES.include?(entry.name.to_s.downcase)
          end
          return source unless arg && arg.value
          return source unless source.origin

          source.origin.locality = Terminology.locality(
            type: arg.name.to_s.downcase,
            reference_from: arg.value.to_s.strip
              .sub(/\A["'“”‘’]+/, "").sub(/["'“”‘’]+\z/, ""),
          )
          source
        end

        # ---- localization ------------------------------------------------

        # The flavor's own i18n dictionary (i18nyaml) overrides the shared
        # label packs; an empty value suppresses the label (OIML carries no
        # terms boilerplate).
        def document_label(key, language = nil)
          custom = flavor_document_label(key, language)
          custom.nil? ? super : custom
        end

        def flavor_document_label(key, language)
          dictionary = flavor_dictionary(language)
          return unless dictionary.key?(key.to_s)

          dictionary[key.to_s].to_s
        end

        def flavor_dictionary(language)
          @flavor_dictionary ||= {}
          lang = (language || "en").to_s
          @flavor_dictionary[lang] ||= begin
            path = @node&.attr("i18nyaml")
            unless path && File.file?(path)
              path = File.expand_path("../i18n/#{lang}.yaml", __dir__)
            end
            if File.file?(path)
              YAML.safe_load_file(path) || {}
            else
              {}
            end
          end
        end

        # ---- boilerplate -------------------------------------------------

        # The flavor's copyright statement (boilerplate-authority) overrides
        # the shared ISO template.
        def boilerplate_template_path
          authority = @node&.attr("boilerplate-authority")
          return authority if authority && !authority.empty? &&
            File.file?(authority)

          super
        end

        def boilerplate_template_vars(root)
          super.merge("docyear" => boilerplate_docyear(root))
        end

        def boilerplate_docyear(root)
          copyright = Array(root.bibdata&.copyright).first
          copyright&.from.to_s
        end

        # A boilerplate template may align more than one paragraph opening
        # with the same text (the OIML address block appears in both the
        # copyright and feedback statements); pair each [align=...] with the
        # next matching paragraph in order rather than the first.
        def align_paragraphs(core, aligns)
          map = {}.compare_by_identity
          return map if aligns.empty?

          paragraphs = []
          collect_paragraphs(core, paragraphs)
          offset = 0
          aligns.each do |align, start_text|
            index = (offset...paragraphs.length).find do |i|
              paragraphs[i].content.to_s.strip.start_with?(start_text)
            end
            next unless index

            map[paragraphs[index]] = align
            offset = index + 1
          end
          map
        end
      end
    end
  end
end
