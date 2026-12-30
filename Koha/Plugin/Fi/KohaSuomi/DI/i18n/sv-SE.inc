[%
    T = {
        configure_title                = "REST API för discovery-gränssnitt – Konfiguration",
        configure_home                 = "Hem",
        configure_plugins              = "Tillägg",
        configure_plugin_name          = "REST API-tillägg för Koha för discovery-gränssnitt",
        configure_configuration        = "Konfiguration",
        configure_heading              = "Meddelandekanalernas synlighet",
        configure_not_saved            = "Konfigurationen sparades inte:",
        configure_intro                = "Som standard visas och accepteras alla meddelandekanaler som har
            konfigurerats i Kohas databas (<code>message_transports</code>) av detta
            tilläggs API,
            och huruvida ett alternativ kan begäras som sammanfattning styrs av
            kolumnen <code>is_digest</code>. Den här sidan styr, per
            meddelandealternativ, vilka kanaler discovery-gränssnittet (t.ex. Finna)
            visar för låntagarna och accepterar i ändringsbegäranden, samt om
            sammanfattnings-/enstaka-meddelandevalet döljs eller tvingas.",
        configure_rules_intro          = "När ett alternativ är inställt på <strong>Alla konfigurerade kanaler</strong>
            — eller när meddelandealternativet inte har någon egen regel —
            begränsas ingenting: alla kanaler som har konfigurerats i Koha visas
            och accepteras för alternativet som tidigare. Detta är standardvalet,
            och befintliga val påverkas inte. Har ett meddelandealternativ en egen
            regel åsidosätter den alltid *-standardvärdet. Kanalerna som visas i
            kryssrutorna är de leveransbara enligt databasen, med en anteckning
            om sammanfattningsbeteende.",
        configure_col_option           = "Meddelandealternativ",
        configure_col_expose           = "Kanaler som visas",
        configure_col_transports       = "Tillgängliga kanaler",
        configure_col_digest           = "Sammanfattningsval",
        configure_wildcard_default     = "(standard för alternativ utan egen regel)",
        configure_not_in_database      = "(finns inte i databasen)",
        configure_mode_all             = "Alla konfigurerade kanaler",
        configure_mode_selected        = "Endast markerade kanaler",
        configure_mode_none            = "Inga (alternativet dolt i Finna)",
        configure_digestmode_default   = "Databasstandard",
        configure_digestmode_never     = "Endast enstaka meddelanden (dölj sammanfattningsval)",
        configure_digestmode_only      = "Endast sammanfattningar (dölj enstaka-meddelandeval)",
        configure_label_digest_mixed   = "sammanfattning och enstaka",
        configure_label_digest_only    = "endast sammanfattning",
        configure_reason_syspref       = "dold av systeminställning",
        configure_reason_no_rows       = "inte konfigurerad i databasen",
        configure_no_transports        = "Inga kanaler har konfigurerats i databasen",
        configure_save                 = "Spara konfiguration",
        configure_notes                = "Anteckningar",
        configure_note_sysprefs        = "Kanaler som för närvarande döljs av systeminställningar visas gråa
            och kan inte ändras här: SuomiFiMessaging styr <code>suomifi</code>,
            TalkingTechItivaPhoneNotification styr <code>itiva</code> och
            <code>phone</code>, och SMSSendDriver styr <code>sms</code>. Poster som
            redan finns i en sparad tillåtelselista för en grå kanal behålls vid
            sparande och blir redigerbara igen när systeminställningar
            aktiveras.",
        configure_note_digest          = "Att dölja ett sammanfattningsläge (endast enstaka meddelanden /
            endast sammanfattningar) tar också bort kanaler som inte är
            konfigurerade för det kvarvarande läget och tvingar
            <code>wants_digest</code> därefter vid sparande.",
    }
%]
