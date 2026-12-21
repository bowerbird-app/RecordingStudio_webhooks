# frozen_string_literal: true

require_relative "test_helper"

class FilterFieldsChoiceLabelsTest < Minitest::Test
  def test_filter_fields_map_labeled_hash_options_and_keep_webhooks_label_rules
    filter_fields = File.read(
      File.expand_path("../app/views/recording_studio_admin/screens/_filter_fields.html.erb", __dir__)
    )

    assert_includes filter_fields, "RecordingStudioAdmin::Definitions::FilterDefinition"
    assert_includes filter_fields, "filter_definition.choice_value(entry)"
    assert_includes filter_fields, "filter_definition.choice_label("
    assert_includes filter_fields, "entry[:value] || entry[\"value\"]"
    assert_includes filter_fields, "entry[:label] || entry[\"label\"]"
    assert_includes filter_fields, "filter.options[:display_label].presence || filter.key.to_s.humanize"
    assert_includes filter_fields, "option_label = truncate(option_label, length: 30) if endpoint_filter"
    assert_includes filter_fields, "use_raw_option_label = filter.key.to_sym == :action_name"
    assert_includes filter_fields,
                    "filter.options.slice(:searchable, :search_mode, :search_param, :search_endpoint).compact"
  end
end
