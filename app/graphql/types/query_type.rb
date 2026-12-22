# rubocop:disable Metrics/ClassLength
# rubocop:disable Metrics/MethodLength
module Types
  class QueryType < Types::BaseObject
    # Add root-level fields here.
    # They will be entry points for queries on your schema.

    field :ping, String, null: false, description: 'Is this thing on?'

    def ping
      'Pong!'
    end

    field :record_id, RecordType, null: false,
                                  description: 'Retrieve one timdex record' do
      argument :id, String, required: true
      argument :index, String, required: false, default_value: nil,
                               description: 'It is not recommended to provide an index value unless we have provided ' \
                                            'you with one for your specific use case'
    end

    field :info, InfoType, null: false, description: 'Information about the current endpoint'

    def info
      i = Timdex::OSClient.info
      Rails.logger.info(i)
      i
    end

    def record_id(id:, index:)
      result = Retrieve.new.fetch(id, Timdex::OSClient, index)
      result['hits']['hits'].first['_source']
    rescue OpenSearch::Transport::Transport::Errors::NotFound
      raise GraphQL::ExecutionError, "Record '#{id}' not found"
    end

    field :search, SearchType, null: false,
                               description: 'Search for timdex records' do
      argument :searchterm, String, required: false, default_value: nil, description: 'Query all searchable fields'
      argument :citation, String, required: false, default_value: nil, description: 'Search by citation information'
      argument :contributors, String, required: false, default_value: nil,
                                      description: 'Search by contributor name; e.g., author, editor, etc.'
      argument :funding_information, String, required: false, default_value: nil,
                                             description: 'Search by funding information; e.g., funding source, ' \
                                                          'award name, etc.'
      argument :geodistance, GeodistanceType, required: false, default_value: nil,
                                              description: 'Search within a certain distance of a specific location'
      argument :geobox, GeoboxType, required: false, default_value: nil,
                                    description: 'Search within a specified box'
      argument :identifiers, String, required: false, default_value: nil,
                                     description: 'Search by unique indentifier; e.g., ISBN, DOI, etc.'
      argument :locations, String, required: false, default_value: nil, description: 'Search by locations'
      argument :subjects, String, required: false, default_value: nil, description: 'Search by subject terms'
      argument :title, String, required: false, default_value: nil, description: 'Search by title'
      argument :from, String, required: false, default_value: '0',
                              description: 'Search result number to begin with (the first result is 0)'
      argument :per_page, Integer, required: false, default_value: 20,
                                   description: 'Number of results per page. Defaults to 20.'
      argument :fulltext, Boolean, required: false, default_value: false,
                                   description: 'Include fulltext field in search? Defaults to false.'
      argument :index, String, required: false, default_value: nil,
                               description: 'It is not recommended to provide an index value unless we have provided ' \
                                            'you with one for your specific use case'

      argument :source, String, required: false, default_value: 'All', deprecation_reason: 'Use `sourceFilter`'
      argument :boolean_type, String, required: false, default_value: 'OR',
                                      description: 'How to join multiword queries. Defaults to "OR" which means any ' \
                                                   'of the words much match. Options include: "OR", "AND"'
      argument :multi_match_type, String, required: false,
                                         description: 'Lexical multi-match type, best_fields or cross_fields.'
      argument :title_author_boost, Boolean, required: false, default_value: false,
                                                               description: 'Boost title and author matches inferred from the keyword query.'
      argument :partial_title_phrase_boost, Boolean, required: false, default_value: false,
                                                    description: 'Boost a partial title phrase without requiring a contributor.'
      argument :title_phrase_contributor_boost, Boolean, required: false, default_value: false,
                                                         description: 'Boost a title phrase paired with a contributor.'
      argument :expanded_title_boosts, Boolean, required: false,
                                               description: 'Enable expanded lexical title boosts.'
      argument :query_mode, String, required: false, default_value: 'keyword',
                                    description: 'Search mode: "keyword" (lexical search), "semantic" (vector search), or "hybrid" (both)'
      argument :use_global_scoring, Boolean, required: false, default_value: false,
                                             description: 'Calculate relevance scores globally across all shards ' \
                                                          'instead of per-shard. Defaults to false.'

      # applied filters
      argument :access_to_files_filter, [String],
               required: false, default_value: nil,
               description: 'Filter results by access type. Use the `AccessToFiles` ' \
                            'aggregation for a list of possible values. Multiple ' \
                            'values are ORed.'

      argument :content_type_filter, [String], required: false, default_value: nil,
                                               description: 'Filter results by content type. Use the `contentType` ' \
                                                            'aggregation for a list of possible values. Multiple ' \
                                                            'values are ANDed.'
      argument :contributors_filter, [String], required: false, default_value: nil,
                                               description: 'Filter results by contributor. Use the `contributors` ' \
                                                            'aggregation for a list of possible values. Multiple ' \
                                                            'values are ANDed.'
      argument :format_filter, [String], required: false, default_value: nil,
                                         description: 'Filter results by format. Use the `format` aggregation for a ' \
                                                      'list of possible values. Multiple values are ANDed.'
      argument :languages_filter, [String], required: false, default_value: nil,
                                            description: 'Filter results by language. Use the `languages` ' \
                                                         'aggregation for a list of possible values. Multiple values ' \
                                                         'are ANDed.'
      argument :literary_form_filter, String, required: false, default_value: nil,
                                              description: 'Filter results by fiction or nonfiction'
      argument :places_filter, [String], required: false, default_value: nil,
                                         description: 'Filter by places. Use the `places` aggregation ' \
                                                      'for a list of possible values. Multiple values are ANDed.'
      argument :source_filter, [String], required: false, default_value: nil,
                                         description: 'Filter by source record system. Use the `sources` aggregation ' \
                                                      'for a list of possible values. Multiple values are ORed.'
      argument :subjects_filter, [String], required: false, default_value: nil,
                                           description: 'Filter by subject terms. Use the `contentType` aggregation ' \
                                                        'for a list of possible values. Multiple values are ANDed.'

      argument :tuning_parameters_input, TuningParametersInputType, required: false, default_value: nil,
                                                                    description: 'Experimental tuning parameters ' \
                                                                                 'for semantic search. Not ' \
                                                                                 'recommended for use.'
    end

    def search(searchterm:, citation:, contributors:, funding_information:, geodistance:, geobox:, identifiers:,
               locations:, subjects:, title:, index:, source:, from:, boolean_type:, fulltext:, per_page: 20,
               query_mode: 'keyword', use_global_scoring: false, tuning_parameters_input: nil,
               multi_match_type: nil, expanded_title_boosts: nil, title_phrase_contributor_boost: false,
               partial_title_phrase_boost: false, title_author_boost: false, **filters)
      if multi_match_type && !%w[best_fields cross_fields].include?(multi_match_type)
        raise GraphQL::ExecutionError, 'multiMatchType must be best_fields or cross_fields'
      end

      analyzer_data = context[:graphql_analysis] || {}

      query = construct_query(searchterm, citation, contributors, funding_information, geodistance, geobox, identifiers,
                              locations, subjects, title, source, boolean_type, filters, per_page, query_mode)

      query[:multi_match_type] = multi_match_type unless multi_match_type.nil?
      query[:expanded_title_boosts] = expanded_title_boosts unless expanded_title_boosts.nil?

      query[:title_author_boost] = true if title_author_boost
      query[:partial_title_phrase_boost] = true if partial_title_phrase_boost
      query[:title_phrase_contributor_boost] = true if title_phrase_contributor_boost

      semantic_options = validate_and_build_semantic_options(tuning_parameters_input)

      results = Opensearch.new.search(from, query, Timdex::OSClient, highlight: highlight_requested?, index: index,
                                                                     fulltext: fulltext, query_mode: query_mode,
                                                                     requested_aggregations: requested_aggregations,
                                                                     use_global_scoring: use_global_scoring,
                                                                     semantic_options: semantic_options)

      response = {}
      response[:hits] = results['hits']['total']['value']
      response[:records] = inject_hits_fields_into_source(results['hits']['hits'])
      response[:aggregations] = collapse_buckets(results['aggregations'])

      context[:graphql_search_events]&.push(
        searchterm: format_searchterm_for_log(searchterm),
        query_mode: query_mode,
        timdex_result_count: response[:hits],
        used_deprecated_fields: analyzer_data[:used_deprecated_fields] || [],
        used_deprecated_arguments: analyzer_data[:used_deprecated_arguments] || []
      )

      response
    end

    def highlight_requested?
      used_fields = context.dig(:graphql_analysis, :used_fields) || []
      used_fields.include?('Record.highlight')
    end

    # Convert aggregation fields to format expected by aggregations model.
    # We believe format was set to `content_format` because when TIMDEX was a rest REST API, the
    # format parameter would likely have triggered the format feature (i.e. format html, format
    # json, format xml, etc). We are retaining this out of caution.
    def requested_aggregation_field(field_name)
      return :content_format if field_name == 'format'

      field_name.underscore.to_sym
    end

    def requested_aggregations
      used_fields = context.dig(:graphql_analysis, :used_fields) || []
      used_fields.select { |field| field.start_with?('Aggregations.') }
                 .map { |field| requested_aggregation_field(field.sub('Aggregations.', '')) }
    end

    # Long-term, we will probably want to define these fields discretely in RecordType. However, this might end up
    # adding confusion while we are maintaining deprecated fields in that class. We should refactor this either soon
    # after removing GraphQL V1 or as part of that work.
    def inject_hits_fields_into_source(hits)
      modded_sources = []
      hits.each do |hit|
        source = hit['_source']
        source['highlight'] = hit['highlight']
        source['score'] = hit['_score']
        modded_sources << source
      end
      modded_sources
    end

    def construct_query(searchterm, citation, contributors, funding_information, geodistance, geobox, identifiers,
                        locations, subjects, title, source, boolean_type, filters, per_page, query_mode = 'keyword')
      query = {}
      query[:q] = searchterm
      query[:query_mode] = query_mode
      query[:boolean_type] = boolean_type
      query[:citation] = citation
      query[:contributors] = contributors
      query[:funding_information] = funding_information
      query[:geodistance] = geodistance
      query[:geobox] = geobox
      query[:identifiers] = identifiers
      query[:locations] = locations
      query[:per_page] = per_page
      query[:subjects] = subjects
      query[:title] = title
      query[:access_to_files_filter] = filters[:access_to_files_filter]
      query[:collection_filter] = filters[:collection_filter]
      query[:content_format_filter] = filters[:format_filter]
      query[:content_type_filter] = filters[:content_type_filter]
      query[:contributors_filter] = filters[:contributors_filter]
      query[:languages_filter] = filters[:languages_filter]
      query[:literary_form_filter] = filters[:literary_form_filter]
      query[:places_filter] = filters[:places_filter]
      query = source_deprecation_handler(query, filters[:source_filter], source)
      query[:subjects_filter] = filters[:subjects_filter]
      query
    end

    # source_deprecation_handler prefers our new `sourceFilter` array but will fall back on the
    # depreacted `source` String if it is present and the new version is not
    def source_deprecation_handler(query, new_source, old_source)
      query[:source_filter] = [old_source] if old_source != 'All' && old_source.present?
      query[:source_filter] = new_source if new_source != 'All' && new_source.present?
      query
    end

    def format_searchterm_for_log(searchterm)
      return '[missing]' if searchterm.blank?

      searchterm.to_s.truncate(200)
    end

    def validate_and_build_semantic_options(tuning_parameters)
      return {} if tuning_parameters.blank?

      semantic_options = {}

      if tuning_parameters[:must_boost_threshold].present?
        threshold = tuning_parameters[:must_boost_threshold]
        unless threshold.between?(0.0, 1.0)
          raise GraphQL::ExecutionError,
                "tuningParametersInput.mustBoostThreshold must be between 0.0 and 1.0, got #{threshold}"
        end

        semantic_options[:must_boost_threshold] = threshold
      end

      if tuning_parameters[:drop_boost_threshold].present?
        threshold = tuning_parameters[:drop_boost_threshold]
        unless threshold.between?(0.0, 1.0)
          raise GraphQL::ExecutionError,
                "tuningParametersInput.dropBoostThreshold must be between 0.0 and 1.0, got #{threshold}"
        end

        semantic_options[:drop_boost_threshold] = threshold
      end

      if tuning_parameters[:short_query_max_tokens].present?
        tokens = tuning_parameters[:short_query_max_tokens]
        unless tokens.positive?
          raise GraphQL::ExecutionError,
                "tuningParametersInput.shortQueryMaxTokens must be greater than 0, got #{tokens}"
        end

        semantic_options[:short_query_max_tokens] = tokens
      end

      semantic_options
    end

    def collapse_buckets(es_aggs)
      return nil if es_aggs.nil? || es_aggs.empty?

      {
        access_to_files: es_aggs.dig('access_to_files', 'only_file_access', 'access_types', 'buckets'),
        contributors: es_aggs.dig('contributors', 'contributor_names', 'buckets'),
        source: es_aggs.dig('source', 'buckets'),
        subjects: es_aggs.dig('subjects', 'subject_names', 'buckets'),
        places: es_aggs.dig('places', 'only_spatial', 'place_names', 'buckets'),
        languages: es_aggs.dig('languages', 'buckets'),
        literary_form: es_aggs.dig('literary_form', 'buckets'),
        format: es_aggs.dig('content_format', 'buckets'),
        content_type: es_aggs.dig('content_type', 'buckets')
      }.compact
    end
  end
end
# rubocop:enable Metrics/ClassLength
# rubocop:enable Metrics/MethodLength
