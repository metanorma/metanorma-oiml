# frozen_string_literal: true

require "relaton/oiml"

module Metanorma
  module Oiml
    module Document
      class Builder < ::Metanorma::Iso::Document::Builder
        # The OIML bibliographic record: the ISO bibliographic record with the
        # flavor's publisher organization (from the document attributes), and
        # with an organization's abbreviation emitted only when it is known.
        class Bibdata < ::Metanorma::Iso::Document::Builder::Bibdata
          def self.build(node, converter: nil)
            new(node, converter).build
          end

          private

          def contributors
            list = []
            if attr("corporate-author")
              list.concat(organizational_contributors("corporate-author", "author"))
            else
              list.concat(organizational_contributors(%w(publisher pub), "author",
                                                       default: default_publisher))
            end
            list.concat(committee_contributors(agency: corporate_agency, approval: false))
            list << contributor("authorizer", description: "Agency",
                                organization: plain_organization(authorizer_agency))
            list.concat(secretariat_contributor)
            list.concat(organizational_contributors(%w(publisher pub), "publisher",
                                                    default: default_publisher))
            list.concat(committee_contributors(agency: approval_agency, approval: true))
            list.concat(organizational_contributors("sponsor", "enabler"))
            list.concat(organizational_contributors("authorizer", "authorizer"))
            list
          end

          # The authorizer agency of the ISO record: the document's approval
          # agency, or its publisher organization for a flavor without one.
          def authorizer_agency
            attr("approval-agency") || corporate_agency
          end

          # The organization for a name: the flavor's publisher organization
          # carries the publisher abbreviation (publisher_abbr) from the
          # document attributes; any other organization resolves through the
          # Relaton organization register, and an unknown organization keeps
          # its name without an abbreviation.
          def organization(name)
            name = name.to_s
            return publisher_organization(name) if publisher_name?(name)

            record = organization_record(name)
            return organization_model(name) unless record

            abbreviation = record.abbreviation.to_s
            return organization_model(name) if abbreviation.empty?

            organization_model(organization_name(abbreviation), abbreviation)
          end

          # An organization without a publisher abbreviation: the agency an
          # authorizer committee comes from (the publisher name as written).
          def plain_organization(name)
            name = name.to_s
            record = organization_record(name)
            return organization_model(name) unless record

            abbreviation = record.abbreviation.to_s
            return organization_model(name) if abbreviation.empty?

            organization_model(organization_name(abbreviation), abbreviation)
          end

          def publisher_organization(name)
            organization_model(name, attr("publisher_abbr").to_s.strip)
          end

          def organization_model(name, abbreviation = nil)
            org = B::Organization.new(
              name: [B::TypedLocalizedString.new(content: name)],
            )
            unless abbreviation.nil? || abbreviation.empty?
              org.abbreviation = B::LocalizedString.new(content: abbreviation)
            end
            org
          end

          def publisher_name?(name)
            publishers = split_csv(attr("publisher"))
            !publishers.nil? && publishers.include?(name)
          end
        end
      end
    end
  end
end
