[%
    T = {
        configure_title                = "REST API discovery-käyttöliittymiä varten – Asetukset",
        configure_home                 = "Etusivu",
        configure_plugins              = "Liitännäiset",
        configure_plugin_name          = "REST API -liitännäinen Kohan discovery-käyttöliittymille",
        configure_configuration        = "Asetukset",
        configure_heading              = "Viestinvälitystapojen näkyvyys",
        configure_not_saved            = "Asetuksia ei tallennettu:",
        configure_intro                = "Oletuksena kaikki Kohan tietokantaan (<code>message_transports</code>)
            määritetyt viestinvälitystavat näkyvät ja hyväksytään tämän liitännäisen
            rajapinnan kautta.
            Koostevaihtoehto määräytyy tietokannan <code>is_digest</code>-sarakkeen mukaan.
            Tällä sivulla voidaan viestiasetusta kohti määrätä, mitkä välitystavat
            discovery-käyttöliittymä (esim. Finna) näyttää asiakkaille ja hyväksyy
            muokkauspyynnöissä, sekä piilotetaanko tai pakotetaan kooste/yksittäisviesti-valinta.",
        configure_rules_intro          = "Kun asetuksena on <strong>Kaikki määritetyt välitystavat</strong> — tai
            kun viestiasetuksella ei ole omaa sääntöä — mitään ei rajata: kaikki
            Kohaan määritetyt välitystavat näkyvät ja hyväksytään asetusta kohden
            kuten ennenkin. Tämä on oletus, eivätkä asiakkaiden nykyiset valinnat
            muutu. Jos viestiasetuksella on oma sääntö, se ohittaa aina
            *-oletuksen. Valintaruuduissa näytetyt
            välitystavat ovat tietokannan mukaan toimitettavissa olevat, ja niiden
            perässä on koostetieto.",
        configure_col_option           = "Viestiasetus",
        configure_col_expose           = "Näytettävät välitystavat",
        configure_col_transports       = "Käytettävissä olevat välitystavat",
        configure_col_digest           = "Koosteasetus",
        configure_wildcard_default     = "(oletus viestiasetuksilla, joilla ei ole omaa sääntöä)",
        configure_not_in_database      = "(ei tietokannassa)",
        configure_mode_all             = "Kaikki määritetyt välitystavat",
        configure_mode_selected        = "Vain valitut välitystavat",
        configure_mode_none            = "Ei yhtään (piilotettu Finnaan)",
        configure_digestmode_default   = "Tietokannan oletus",
        configure_digestmode_never     = "Vain yksittäisviestit (piilota koostevalinta)",
        configure_digestmode_only      = "Vain koosteet (piilota yksittäisviesti-valinta)",
        configure_label_digest_mixed   = "kooste ja yksittäisviestit",
        configure_label_digest_only    = "vain kooste",
        configure_reason_syspref       = "järjestelmäasetuksen piilottama",
        configure_reason_no_rows       = "ei määritetty tietokannassa",
        configure_no_transports        = "Tietokantaan ei ole määritetty välitystapoja",
        configure_save                 = "Tallenna asetukset",
        configure_notes                = "Huomautukset",
        configure_note_sysprefs        = "Järjestelmäasetusten tällä hetkellä piilottamat välitystavat näytetään
            harmaina eivätkä ole muokattavissa täällä: SuomiFiMessaging ohjaa
            <code>suomifi</code>-välitystapaa, TalkingTechItivaPhoneNotification
            <code>itiva</code>- ja <code>phone</code>-välitystapoja sekä
            SMSSendDriver <code>sms</code>-välitystapaa. Tallennetun sallittujen listan
            harmaaksi jäävät rivit säilyvät tallennettaessa ja palautuvat muokattaviksi,
            kun järjestelmäasetuksia otetaan käyttöön.",
        configure_note_digest          = "Koostetilan piilottaminen (vain yksittäisviestit / vain koosteet)
            poistaa myös välitystavat, joita ei ole määritetty jäljellä olevaan
            tilaan, ja pakottaa <code>wants_digest</code>-arvon vastaavaksi
            tallennettaessa.",
    }
%]
