[%
    T = {
        configure_title                = "REST API for discovery interfaces Configuration",
        configure_home                 = "Home",
        configure_plugins              = "Plugins",
        configure_plugin_name          = "REST API for discovery interfaces",
        configure_configuration        = "Configuration",
        configure_heading              = "Messaging transport exposure",
        configure_not_saved            = "Configuration not saved:",
        configure_intro                = "By default every message transport configured in the Koha database
            (<code>message_transports</code>) is exposed and accepted by this
            plugin's API, and whether an option can be requested as a digest follows the
            <code>is_digest</code> column. This page controls, per messaging
            option, which transports the discovery interface (e.g. Finna) shows to
            patrons and accepts in modification requests, and whether the
            digest/single-message option is hidden or forced.",
        configure_rules_intro          = "When an option is set to <strong>All configured transports</strong>
            — or the messaging option has no rule of its own — nothing is
            restricted: every transport configured in Koha remains visible and
            acceptable for it. This is the default, and existing selections are
            unchanged. If a messaging option has its own rule, that rule always
            overrides the * default. Transports shown in the checkboxes are
            the ones deliverable according to the database, annotated with their
            digest behavior.",
        configure_col_option           = "Messaging option",
        configure_col_expose           = "Transports to expose",
        configure_col_transports       = "Available transports",
        configure_col_digest           = "Digest option",
        configure_wildcard_default     = "(default for options without their own rule)",
        configure_not_in_database      = "(not in database)",
        configure_mode_all             = "All configured transports",
        configure_mode_selected        = "Only checked transports",
        configure_mode_none            = "None (option hidden in Finna)",
        configure_digestmode_default   = "Database default",
        configure_digestmode_never     = "Single messages only (hide digest option)",
        configure_digestmode_only      = "Digests only (hide single option)",
        configure_label_digest_mixed   = "digest and single",
        configure_label_digest_only    = "digest only",
        configure_reason_syspref       = "hidden by system preference",
        configure_reason_no_rows       = "not configured in the database",
        configure_no_transports        = "No transports configured in the database",
        configure_save                 = "Save configuration",
        configure_notes                = "Notes",
        configure_note_sysprefs        = "Transports currently hidden by system preferences are shown
            grayed out and cannot be toggled here: SuomiFiMessaging gates
            <code>suomifi</code>, TalkingTechItivaPhoneNotification gates
            <code>itiva</code> and <code>phone</code>, and SMSSendDriver
            gates <code>sms</code>. Entries already in a saved allow-list for
            a grayed-out transport are preserved on save and become editable
            again when the system preferences are enabled.",
        configure_note_digest          = "Hiding a digest mode (Single messages only / Digests only) also
            drops transports that are not configured for the remaining mode,
            and forces <code>wants_digest</code> accordingly on save.",
    }
%]
