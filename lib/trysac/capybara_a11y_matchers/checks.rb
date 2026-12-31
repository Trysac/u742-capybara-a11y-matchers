# frozen_string_literal: true

require_relative "checks/dom"
require_relative "checks/references"
require_relative "checks/names"
require_relative "checks/forms"
require_relative "checks/headings"
require_relative "checks/landmarks"
require_relative "checks/aria"
require_relative "checks/ids"
require_relative "checks/contrast"
require_relative "checks/tabindex"

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Individual accessibility checks.
    module Checks
      # Selectors for elements that require an accessible name.
      ACCESSIBLE_NAME_ELEMENTS = [
        "button",
        "a[href]",
        "input:not([type='hidden']):not([type='submit']):not([type='reset']):not([type='button']):not([type='image'])",
        "textarea",
        "select",
        "img",
        "[role='button']",
        "[role='link']"
      ].join(", ").freeze

      # Selectors for form fields that need labels.
      LABEL_REQUIRED_FIELDS = [
        "input:not([type='hidden']):not([type='submit']):not([type='reset']):not([type='button']):not([type='image'])",
        "textarea",
        "select"
      ].join(", ").freeze

      # ARIA roles recognised by the validator.
      VALID_ARIA_ROLES = %w[
        alert alertdialog application article banner button cell checkbox
        columnheader combobox complementary contentinfo definition dialog
        directory document feed figure form grid gridcell group heading img
        link list listbox listitem log main marquee math menu menubar
        menuitem menuitemcheckbox menuitemradio navigation none note option
        presentation progressbar radio radiogroup region row rowgroup rowheader
        scrollbar search searchbox separator slider spinbutton status switch
        tab table tablist tabpanel term textbox timer toolbar tooltip tree
        treegrid treeitem
      ].freeze

      # ARIA attributes recognised by the validator.
      VALID_ARIA_ATTRIBUTES = %w[
        aria-activedescendant aria-atomic aria-autocomplete aria-busy
        aria-checked aria-colcount aria-colindex aria-colspan aria-controls
        aria-current aria-describedby aria-details aria-disabled
        aria-dropeffect aria-errormessage aria-expanded aria-flowto
        aria-grabbed aria-haspopup aria-hidden aria-invalid aria-keyshortcuts
        aria-label aria-labelledby aria-level aria-live aria-modal
        aria-multiline aria-multiselectable aria-orientation aria-owns
        aria-placeholder aria-posinset aria-pressed aria-readonly
        aria-relevant aria-required aria-roledescription aria-rowcount
        aria-rowindex aria-rowspan aria-selected aria-setsize aria-sort
        aria-valuemax aria-valuemin aria-valuenow aria-valuetext
      ].freeze

      # Selectors for each supported landmark role.
      LANDMARK_SELECTORS = {
        main: "main, [role='main']",
        navigation: "nav, [role='navigation']",
        banner: "header, [role='banner']",
        contentinfo: "footer, [role='contentinfo']",
        complementary: "aside, [role='complementary']",
        form: "form, [role='form']",
        search: "[role='search']",
        region: "[role='region']"
      }.freeze

      # Ordered mapping of rule names to check callables.
      CHECKS = {
        accessible_names: ->(node) { check_accessible_names(node) },
        labelled_fields: ->(node) { check_labelled_fields(node) },
        ordered_headings: ->(node) { check_ordered_headings(node) },
        landmarks: ->(node) { check_landmarks(node) },
        valid_aria: ->(node) { check_valid_aria(node) },
        unique_ids: ->(node) { check_unique_ids(node) },
        contrast: ->(node) { check_contrast(node) },
        no_positive_tabindex: ->(node) { check_no_positive_tabindex(node) }
      }.freeze

      # The names of every rule, in order.
      RULES = CHECKS.keys.freeze
    end
  end
end
