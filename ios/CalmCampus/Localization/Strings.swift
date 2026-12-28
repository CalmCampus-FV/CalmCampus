import Foundation

/// Every user-facing string in the three app languages. Kept in code (not .strings files) so
/// the language can be switched at runtime and so unit tests can check all of it.
/// Wording rules live in CLAUDE.md: no em or en dashes, wellness wording, no detection claims.
enum S: String, CaseIterable {
    case disclaimer, staysOnPhone
    case welcomeTitle, welcomeLead, welcomePoint1, welcomePoint2, welcomePoint3, welcomePoint4, welcomeStart
    case welcomeHealthTitle, welcomeHealthBody, welcomeHealthNotNow
    case tabCheckin, tabWeeks, tabSupport, tabAbout
    case homeTitle, homeLead, homeStart, homeDoneTitle, homeDoneBody, homeRedo, homeViewResult
    case progress, yes, no, back, skip, checkinHeading
    case qSleep, qPlanning, qEnergy, qConnection
    case noticedSleep, noticedPlanning, noticedEnergy, noticedConnection
    case resultKicker, resultNoticedHeading, resultNoneNoticed, resultAllSkipped, resultNextHeading
    case steadyNext, seeSupport, saved, backHome
    case saveFailedTitle, saveFailedBody, saveFailedClose
    case steadyPill, steadyTitle, steadyBody
    case noticePill, noticeTitle, noticeBody
    case supportPill, supportTitle, supportBody
    case carePill, careTitle, careBody
    case historyTitle, historyEmpty, historyWeekOf, historyOpen, historySkipped
    case supportScreenTitle, supportLead, institutionHeading, institutionHelp, institutionNone
    case institutionOther, institutionOtherAdvice, institutionServices, emergencyIntro, emergencyIntroOther
    case countryHeading, countryHelp, countryOther, countryOtherBody, findHelpline, helplinesHeading
    case lineCrisis, lineListening, lineAlways, lineFree, lineCallOrText, lineLanguage, careLineHeading, resultInstitutionHeading
    case call, website, email, emailNote
    case aboutTitle, aboutIntro, aboutCredit, languageHeading, languageDevice
    case reminderHeading, reminderBody, reminderToggle, reminderDenied, notificationTitle, notificationBody
    case feedbackHeading, feedbackBody, feedbackButton, feedbackSubject, feedbackTemplate
    case privacyHeading, privacyBody, privacyPolicyLink, privacyPolicyHint
    case deleteHeading, deleteBody, deleteButton, deleteConfirm, deleteYes, deleteCancel, deleteDone, deleteFailed
    case version
    case healthHeading, healthIntro, healthCardIntro, healthScreenTime, healthConnect, healthHide, healthAccessNote, healthWeekTitle
    case healthSleepLine, healthStepsLine, healthHoursMinutes, healthUsualLine
    case healthLower, healthAbout, healthHigher, healthNotEnough, healthShownHere
    case healthLoading, healthNoData, healthUnavailable
    case healthRegularityLine, healthExerciseLine, healthDaylightLine, healthMindfulLine
    case healthRestingLine, healthVariabilityLine, healthMoodLine
    case healthMinutes, healthBeatsPerMinute, healthMilliseconds
    case healthMoodUsualLine, healthMoodLower, healthMoodHigher, healthRegularityLower, healthRegularityHigher
    case healthMood1, healthMood2, healthMood3, healthMood4, healthMood5, healthMood6, healthMood7
    case healthNameSleep, healthNameRegularity, healthNameSteps, healthNameExercise, healthNameDaylight
    case healthNameMindful, healthNameResting, healthNameVariability, healthNameMood
    case healthPerNight, healthNightToNight, healthPerDay, healthPerSession, healthOnAverage, healthWeekRange, healthShownOnCheckin
    case tagsTitle, tagsLead, tagsDone, tagsSkip, tagsOptional, tagsHeading, tagsMarked
    case tagExams, tagIll, tagTravelled, tagSocial, tagNothing
    case dayLengthShorter, dayLengthLonger, dayLengthSame
    case languageAndCountryHeading

    func text(_ language: AppLanguage) -> String { Self.table[self]!.resolve(language) }

    private static func t(_ en: String, _ nl: String, _ fr: String) -> LocalizedText {
        LocalizedText(en: en, nl: nl, fr: fr)
    }

    static let disclaimerText = t(
        "We are students, not medical professionals. CalmCampus does not diagnose or treat. We strongly suggest talking to a doctor or your student support.",
        "Wij zijn studenten, geen medische professionals. CalmCampus stelt geen diagnoses en behandelt niet. We raden sterk aan om met een huisarts of je studentenondersteuning te praten.",
        "Nous sommes des étudiant·es, pas des professionnel·les de santé. CalmCampus ne pose pas de diagnostic et ne soigne pas. Nous te conseillons vivement d'en parler à un médecin ou au service d'aide aux étudiant·es.")

    /// The one key that may use the word "diagnose": the required disclaimer.
    static let table: [S: LocalizedText] = [
        .disclaimer: disclaimerText,
        .staysOnPhone: t("Your answers stay on this phone.", "Je antwoorden blijven op deze telefoon.",
                         "Tes réponses restent sur ce téléphone."),

        .welcomeTitle: t("Welcome", "Welkom", "Bienvenue"),
        .welcomeLead: t("CalmCampus is a short weekly check-in for students. You answer four yes or no questions about your week, and get a pointer to where you can find support.",
                        "CalmCampus is een korte wekelijkse check-in voor studenten. Je beantwoordt vier ja-of-neevragen over je week en krijgt een wegwijzer naar ondersteuning.",
                        "CalmCampus est un court bilan hebdomadaire pour les étudiant·es. Tu réponds à quatre questions par oui ou non sur ta semaine, et tu reçois une piste pour trouver du soutien."),
        .welcomePoint1: t("It takes less than a minute. Every question can be skipped.",
                          "Het duurt minder dan een minuut. Elke vraag mag je overslaan.",
                          "Cela prend moins d'une minute. Tu peux passer chaque question."),
        .welcomePoint2: t("No account, no tracking. CalmCampus never receives your answers.",
                          "Geen account, geen tracking. CalmCampus krijgt je antwoorden nooit te zien.",
                          "Pas de compte, pas de suivi. CalmCampus ne reçoit jamais tes réponses."),
        .welcomePoint3: t("You can delete everything at any time in About.",
                          "Je kunt alles op elk moment wissen onder Over.",
                          "Tu peux tout supprimer à tout moment dans À propos."),
        .welcomePoint4: t("Optional: on the next screen you can connect Apple Health to see your sleep, activity, time in daylight, mindful minutes, heart rate and State of Mind next to your usual week.",
                          "Optioneel: op het volgende scherm kun je de Gezondheid-app koppelen om je slaap, activiteit, tijd in daglicht, mindfulminuten, hartslag en gemoedstoestand naast je gewoonlijke week te zien.",
                          "Facultatif : sur l'écran suivant, tu peux connecter l'app Santé pour voir ton sommeil, ton activité, ton temps à la lumière du jour, tes minutes de pleine conscience, ton rythme cardiaque et ton état d'esprit à côté de ta semaine habituelle."),
        .welcomeStart: t("Get started", "Aan de slag", "Commencer"),
        .welcomeHealthTitle: t("Apple Health", "Gezondheid-app", "App Santé"),
        .welcomeHealthBody: t("CalmCampus can show your sleep, activity, time in daylight, mindful minutes, heart rate and State of Mind from Apple Health next to your own usual week. It only reads, on this iPhone, and nothing is sent anywhere. Your check-in result stays the same either way, and you can change this later in About.",
                              "CalmCampus kan je slaap, activiteit, tijd in daglicht, mindfulminuten, hartslag en gemoedstoestand uit de Gezondheid-app naast je eigen gewoonlijke week tonen. Het leest alleen, op deze iPhone, en er wordt niets verstuurd. Je check-in resultaat blijft hoe dan ook hetzelfde, en je kunt dit later wijzigen bij Over.",
                              "CalmCampus peut montrer ton sommeil, ton activité, ton temps à la lumière du jour, tes minutes de pleine conscience, ton rythme cardiaque et ton état d'esprit, depuis l'app Santé, à côté de ta semaine habituelle. Il lit seulement, sur cet iPhone, et rien n'est envoyé nulle part. Le résultat de ton bilan reste le même dans tous les cas, et tu peux changer cela plus tard dans À propos."),
        .welcomeHealthNotNow: t("Not now", "Niet nu", "Pas maintenant"),

        .tabCheckin: t("Check-in", "Check-in", "Bilan"),
        .tabWeeks: t("My weeks", "Mijn weken", "Mes semaines"),
        .tabSupport: t("Support", "Ondersteuning", "Soutien"),
        .tabAbout: t("About", "Over", "À propos"),

        .homeTitle: t("A quiet minute for you", "Een rustige minuut voor jou", "Une minute au calme pour toi"),
        .homeLead: t("Four yes or no questions about this past week. It takes less than a minute.",
                     "Vier ja-of-neevragen over de voorbije week. Het duurt minder dan een minuut.",
                     "Quatre questions par oui ou non sur la semaine écoulée. Cela prend moins d'une minute."),
        .homeStart: t("Start this week's check-in", "Start de check-in van deze week", "Commencer le bilan de la semaine"),
        .homeDoneTitle: t("You checked in this week", "Je hebt deze week ingecheckt", "Tu as fait ton bilan cette semaine"),
        .homeDoneBody: t("Thanks for taking a minute. You can redo it if something has changed.",
                         "Bedankt dat je even de tijd nam. Je kunt het opnieuw doen als er iets veranderd is.",
                         "Merci d'avoir pris une minute. Tu peux le refaire si quelque chose a changé."),
        .homeRedo: t("Redo the check-in", "Doe de check-in opnieuw", "Refaire le bilan"),
        .homeViewResult: t("See my result", "Bekijk mijn resultaat", "Voir mon résultat"),

        .progress: t("Question %d of %d", "Vraag %d van %d", "Question %d sur %d"),
        .yes: t("Yes", "Ja", "Oui"),
        .no: t("No", "Nee", "Non"),
        .back: t("Back", "Terug", "Retour"),
        .skip: t("Skip this question", "Sla deze vraag over", "Passer cette question"),
        .checkinHeading: t("This past week", "De voorbije week", "La semaine écoulée"),

        // Wording matches the web preview (CalmWeb quivr.json for en/nl, epfl.json for fr).
        .qSleep: t("This week, has your sleep been worse than usual?",
                   "Was je slaap deze week slechter dan gewoonlijk?",
                   "Cette semaine, ton sommeil a-t-il été moins bon que d'habitude ?"),
        .qPlanning: t("Have you struggled to plan or organise your studies?",
                      "Had je moeite om je studie te plannen of te organiseren?",
                      "As-tu eu du mal à organiser ou à planifier tes études ?"),
        .qEnergy: t("Have you found it hard to get started on things you usually manage?",
                    "Vond je het moeilijk om te beginnen aan dingen die je gewoonlijk wel lukken?",
                    "As-tu eu du mal à te mettre au travail sur ce que tu gères d'habitude ?"),
        .qConnection: t("Have you been avoiding friends, classes or plans more than usual?",
                        "Ging je vrienden, lessen of plannen meer uit de weg dan gewoonlijk?",
                        "As-tu évité tes amis, tes cours ou tes projets plus que d'habitude ?"),

        .noticedSleep: t("Sleep was worse than usual", "Slaap was slechter dan gewoonlijk", "Sommeil moins bon que d'habitude"),
        .noticedPlanning: t("Planning your studies was hard", "Je studie plannen was moeilijk", "Organiser tes études était difficile"),
        .noticedEnergy: t("Getting started was hard", "Beginnen was moeilijk", "Se mettre au travail était difficile"),
        .noticedConnection: t("Avoiding friends, classes or plans", "Vrienden, lessen of plannen uit de weg gaan", "Éviter amis, cours ou projets"),

        .resultKicker: t("Your result", "Je resultaat", "Ton résultat"),
        .resultNoticedHeading: t("What you answered yes to", "Waar je ja op antwoordde", "Ce à quoi tu as répondu oui"),
        .resultNoneNoticed: t("No yes answers this week.", "Geen ja-antwoorden deze week.", "Aucune réponse oui cette semaine."),
        .resultAllSkipped: t("You skipped every question this week. That is fine. You can still look at the support options whenever you like.",
                             "Je sloeg deze week alle vragen over. Dat is prima. Je kunt de ondersteuning altijd bekijken wanneer je wilt.",
                             "Tu as passé toutes les questions cette semaine. Ce n'est pas un problème. Tu peux consulter les soutiens quand tu veux."),
        .resultNextHeading: t("One next step", "Eén volgende stap", "Une prochaine étape"),
        .steadyNext: t("If something changes, support is there whenever you want it.",
                       "Als er iets verandert, is er ondersteuning wanneer je die wilt.",
                       "Si quelque chose change, du soutien est là, quand tu le souhaites."),
        .seeSupport: t("See support options", "Bekijk waar je terechtkunt", "Voir les soutiens possibles"),
        .saved: t("Saved on this phone.", "Bewaard op deze telefoon.", "Enregistré sur ce téléphone."),
        .saveFailedTitle: t("Your check-in was not saved", "Je check-in is niet bewaard", "Ton bilan n'a pas été enregistré"),
        .saveFailedBody: t("Something went wrong on this phone. Your answers are still here, so you can try again.",
                           "Er ging iets mis op deze telefoon. Je antwoorden staan er nog, dus je kunt het opnieuw proberen.",
                           "Un problème est survenu sur ce téléphone. Tes réponses sont toujours là, tu peux donc réessayer."),
        .saveFailedClose: t("OK", "OK", "OK"),
        .backHome: t("Back to check-in", "Terug naar de check-in", "Retour au bilan"),

        .steadyPill: t("Steady", "Stabiel", "Stable"),
        .steadyTitle: t("Things look steady this week", "Het ziet er deze week stabiel uit", "Tout semble stable cette semaine"),
        .steadyBody: t("You did not answer yes to any question. A quick check-in each week gives you a moment to pause.",
                       "Je antwoordde op geen enkele vraag ja. Een korte check-in per week geeft je even een moment om stil te staan.",
                       "Tu n'as répondu oui à aucune question. Un bilan rapide chaque semaine te donne un moment pour faire une pause."),
        .noticePill: t("Worth a pause", "Even stilstaan", "Une pause utile"),
        .noticeTitle: t("One thing stood out", "Eén ding viel op", "Une chose ressort"),
        .noticeBody: t("You answered yes to one question. That is common, and worth a small pause. Talking it through often makes it lighter.",
                       "Je antwoordde op één vraag ja. Dat komt vaak voor en is een korte pauze waard. Erover praten maakt het vaak lichter.",
                       "Tu as répondu oui à une question. C'est courant, et cela mérite une petite pause. En parler allège souvent les choses."),
        .supportPill: t("Worth a conversation", "Een gesprek waard", "Une conversation utile"),
        .supportTitle: t("A few things stood out", "Een paar dingen vielen op", "Quelques choses ressortent"),
        .supportBody: t("You answered yes to more than one question. This could be a good moment to talk to someone. Talking it through can be a good first step.",
                        "Je antwoordde op meer dan één vraag ja. Dit kan een goed moment zijn om met iemand te praten. Erover praten kan een goede eerste stap zijn.",
                        "Tu as répondu oui à plus d'une question. Ce pourrait être un bon moment pour parler à quelqu'un. En parler peut être un bon premier pas."),
        .carePill: t("Take care", "Zorg goed voor jezelf", "Prends soin de toi"),
        .careTitle: t("This week sounds heavy", "Deze week klinkt zwaar", "Cette semaine semble lourde"),
        .careBody: t("Several of your answers were yes. You do not have to carry that alone. A doctor or your student support can look at the whole picture with you, and asking for help is a normal thing to do.",
                     "Meerdere van je antwoorden waren ja. Je hoeft dat niet alleen te dragen. Een huisarts of je studentenondersteuning kan samen met jou naar het geheel kijken, en hulp vragen is heel normaal.",
                     "Plusieurs de tes réponses étaient oui. Tu n'as pas à porter cela seul·e. Un médecin ou le service d'aide aux étudiant·es peut regarder l'ensemble avec toi, et demander de l'aide est tout à fait normal."),

        .historyTitle: t("My weeks", "Mijn weken", "Mes semaines"),
        .historyEmpty: t("No check-ins yet. Your weeks will show up here after the first one.",
                         "Nog geen check-ins. Je weken verschijnen hier na de eerste.",
                         "Pas encore de bilan. Tes semaines apparaîtront ici après le premier."),
        .historyWeekOf: t("Week of %@", "Week van %@", "Semaine du %@"),
        .historyOpen: t("Open result", "Open resultaat", "Ouvrir le résultat"),
        .historySkipped: t("All questions skipped", "Alle vragen overgeslagen", "Toutes les questions passées"),

        .supportScreenTitle: t("Support", "Ondersteuning", "Soutien"),
        .supportLead: t("You can contact any of these at any time. You do not need a result first.",
                        "Je kunt hen op elk moment contacteren. Je hebt daarvoor geen resultaat nodig.",
                        "Tu peux les contacter à tout moment. Tu n'as pas besoin d'un résultat."),
        .institutionHeading: t("Your institution (optional)", "Je instelling (optioneel)", "Ton établissement (facultatif)"),
        .institutionHelp: t("Pick one to see its student services. The check-in works without this.",
                            "Kies er een om de studentendiensten te zien. De check-in werkt ook zonder.",
                            "Choisis-en un pour voir ses services aux étudiant·es. Le bilan fonctionne aussi sans cela."),
        .institutionNone: t("Not chosen", "Niet gekozen", "Non choisi"),
        .institutionOther: t("Other", "Andere", "Autre"),
        .institutionOtherAdvice: t("Your institution's student services can tell you who to talk to. The helplines above are there for everyone.",
                                   "De studentendienst van je eigen instelling kan je zeggen bij wie je terechtkunt. De hulplijnen hierboven zijn er voor iedereen.",
                                   "Le service aux étudiant·es de ton établissement peut te dire à qui t'adresser. Les lignes d'aide ci-dessus sont là pour tout le monde."),
        .institutionServices: t("Student services", "Studentendiensten", "Services aux étudiant·es"),
        .emergencyIntro: t("If you or someone else is in danger or needs help right now, call %@.",
                           "Ben jij of iemand anders in gevaar, of is er nu meteen hulp nodig? Bel %@.",
                           "Si toi ou quelqu'un d'autre est en danger ou a besoin d'aide tout de suite, appelle le %@."),
        .emergencyIntroOther: t("If you or someone else is in danger or needs help right now, call your local emergency number.",
                                "Ben jij of iemand anders in gevaar, of is er nu meteen hulp nodig? Bel het lokale noodnummer.",
                                "Si toi ou quelqu'un d'autre est en danger ou a besoin d'aide tout de suite, appelle le numéro d'urgence local."),
        .countryHeading: t("Your country", "Je land", "Ton pays"),
        .countryHelp: t("Sets the emergency number and the helplines on this screen. It starts from your iPhone's region and is kept on this phone.",
                        "Bepaalt het noodnummer en de hulplijnen op dit scherm. Standaard is dat de regio van je iPhone, en de keuze blijft op deze telefoon.",
                        "Définit le numéro d'urgence et les lignes d'aide de cet écran. Par défaut, c'est la région de ton iPhone, et le choix reste sur ce téléphone."),
        .countryOther: t("Another country", "Een ander land", "Un autre pays"),
        .countryOtherBody: t("CalmCampus does not list numbers for this country yet. Find A Helpline is a free directory of helplines in many countries, where you can look up yours.",
                             "CalmCampus heeft nog geen nummers voor dit land. Find A Helpline is een gratis overzicht van hulplijnen in veel landen, waar je die van jouw land kunt opzoeken.",
                             "CalmCampus n'a pas encore de numéros pour ce pays. Find A Helpline est un annuaire gratuit de lignes d'aide dans de nombreux pays, où tu peux chercher celle de ton pays."),
        .findHelpline: t("Open Find A Helpline", "Open Find A Helpline", "Ouvrir Find A Helpline"),
        .helplinesHeading: t("Helplines", "Hulplijnen", "Lignes d'aide"),
        .lineCrisis: t("For when things feel like too much, including thoughts of suicide, or when you worry about someone.",
                       "Voor als het te veel wordt, ook bij gedachten aan zelfdoding, of als je je zorgen maakt om iemand.",
                       "Quand tout devient trop lourd, y compris en cas de pensées suicidaires, ou si tu t'inquiètes pour quelqu'un."),
        .lineListening: t("Someone to talk to, about anything.", "Iemand om mee te praten, over alles.", "Quelqu'un à qui parler, de tout."),
        .lineAlways: t("Open 24/7", "Dag en nacht open", "Ouvert 24h/24, 7j/7"),
        .lineFree: t("Free", "Gratis", "Gratuit"),
        .lineCallOrText: t("Call or text", "Bellen of sms'en", "Appel ou SMS"),
        .lineLanguage: t("In %@", "In het %@", "En %@"),
        .careLineHeading: t("If you would like to talk to someone today", "Als je vandaag met iemand wilt praten",
                            "Si tu as envie de parler à quelqu'un aujourd'hui"),
        .resultInstitutionHeading: t("At your institution", "Bij je instelling", "Dans ton établissement"),
        .call: t("Call", "Bel", "Appeler"),
        .website: t("Open website", "Open website", "Ouvrir le site web"),
        .email: t("Send an email", "Stuur een e-mail", "Envoyer un e-mail"),
        .emailNote: t("This opens your mail app. Nothing from CalmCampus is attached.",
                      "Dit opent je mailapp. Er wordt niets van CalmCampus bijgevoegd.",
                      "Cela ouvre ton application de messagerie. Rien de CalmCampus n'y est joint."),

        .aboutTitle: t("About", "Over", "À propos"),
        .aboutIntro: t("CalmCampus is a weekly check-in made by students, for students. It is a moment to pause and a pointer to support. It does not give advice, a grade or a verdict on you.",
                       "CalmCampus is een wekelijkse check-in, gemaakt door studenten, voor studenten. Het is een moment om stil te staan en een wegwijzer naar ondersteuning. Het geeft geen advies, geen punt en geen oordeel over jou.",
                       "CalmCampus est un bilan hebdomadaire fait par des étudiant·es, pour des étudiant·es. C'est un moment de pause et une piste vers du soutien. Il ne donne ni conseil, ni note, ni verdict sur toi."),
        .aboutCredit: t("Made by Florian Braùn and Hélène David.", "Gemaakt door Florian Braùn en Hélène David.",
                        "Réalisé par Florian Braùn et Hélène David."),
        .languageHeading: t("Language", "Taal", "Langue"),
        .languageDevice: t("Device language", "Taal van het toestel", "Langue de l'appareil"),
        .reminderHeading: t("Weekly reminder", "Wekelijkse herinnering", "Rappel hebdomadaire"),
        .reminderBody: t("A notification once a week, on Sunday evening. It is scheduled on this phone only. Off by default.",
                         "Eén melding per week, op zondagavond. Ze wordt alleen op deze telefoon ingepland. Standaard uit.",
                         "Une notification par semaine, le dimanche soir. Elle est programmée uniquement sur ce téléphone. Désactivée par défaut."),
        .reminderToggle: t("Remind me weekly", "Herinner me wekelijks", "Me rappeler chaque semaine"),
        .reminderDenied: t("Notifications are turned off for CalmCampus. You can allow them in the iPhone Settings app.",
                           "Meldingen staan uit voor CalmCampus. Je kunt ze toestaan in de app Instellingen van je iPhone.",
                           "Les notifications sont désactivées pour CalmCampus. Tu peux les autoriser dans l'app Réglages de ton iPhone."),
        .notificationTitle: t("Your weekly check-in", "Je wekelijkse check-in", "Ton bilan de la semaine"),
        .notificationBody: t("Take a quiet minute for yourself.", "Neem even een rustige minuut voor jezelf.",
                             "Prends une minute au calme pour toi."),
        .feedbackHeading: t("Send feedback", "Stuur feedback", "Envoyer un retour"),
        .feedbackBody: t("Opens an email draft to the CalmCampus team. Nothing from the app is attached and nothing is sent until you press send.",
                         "Opent een e-mailconcept naar het CalmCampus-team. Er wordt niets uit de app bijgevoegd en er wordt niets verstuurd tot jij op verzenden drukt.",
                         "Ouvre un brouillon d'e-mail à l'équipe CalmCampus. Rien de l'application n'y est joint et rien n'est envoyé tant que tu n'appuies pas sur envoyer."),
        .feedbackButton: t("Send feedback", "Stuur feedback", "Envoyer un retour"),
        .feedbackSubject: t("Feedback on the CalmCampus app", "Feedback op de CalmCampus-app", "Retour sur l'application CalmCampus"),
        .feedbackTemplate: t("What worked well:\n\n\nWhat was unclear:\n\n\nAnything else:\n",
                             "Wat goed werkte:\n\n\nWat onduidelijk was:\n\n\nIets anders:\n",
                             "Ce qui a bien fonctionné :\n\n\nCe qui n'était pas clair :\n\n\nAutre chose :\n"),
        .privacyHeading: t("Your data", "Je gegevens", "Tes données"),
        .privacyBody: t("Your answers, and what you mark about your week, are saved on this phone. CalmCampus never receives them. If you back up your iPhone, that backup can include them. If you connect Apple Health, CalmCampus reads your sleep, activity, time in daylight, mindful minutes, heart rate and State of Mind from it, only on this phone, and never writes to it. There are no accounts, no analytics and no tracking, and the app makes no network calls. It only opens a link or an email draft when you tap one. Screen time is planned.",
                        "Je antwoorden, en wat je over je week aanduidt, worden op deze telefoon bewaard. CalmCampus krijgt ze nooit te zien. Als je een reservekopie van je iPhone maakt, kunnen ze daarin zitten. Als je de Gezondheid-app koppelt, leest CalmCampus daar je slaap, activiteit, tijd in daglicht, mindfulminuten, hartslag en gemoedstoestand uit, alleen op deze telefoon, en schrijft er nooit iets in. Er zijn geen accounts, geen analyses en geen tracking, en de app maakt geen netwerkverbindingen. Ze opent alleen een link of een e-mailconcept als jij daarop tikt. Schermtijd is gepland.",
                        "Tes réponses, et ce que tu indiques sur ta semaine, sont enregistrées sur ce téléphone. CalmCampus ne les reçoit jamais. Si tu sauvegardes ton iPhone, cette sauvegarde peut les contenir. Si tu connectes l'app Santé, CalmCampus y lit ton sommeil, ton activité, ton temps à la lumière du jour, tes minutes de pleine conscience, ton rythme cardiaque et ton état d'esprit, uniquement sur ce téléphone, et n'y écrit jamais rien. Il n'y a ni compte, ni statistiques, ni suivi, et l'application n'établit aucune connexion réseau. Elle n'ouvre un lien ou un brouillon d'e-mail que si tu touches l'un d'eux. Le temps d'écran est prévu."),
        .privacyPolicyLink: t("Privacy policy", "Privacybeleid", "Politique de confidentialité"),
        .privacyPolicyHint: t("Opens in Safari", "Opent in Safari", "S'ouvre dans Safari"),
        .deleteHeading: t("Delete my data", "Wis mijn gegevens", "Supprimer mes données"),
        .deleteBody: t("Removes every answer, every mark of what shaped a week and every setting stored on this phone. It cannot be undone. Access to Apple Health is managed by iOS, in the Health app or in Settings.",
                       "Verwijdert elk antwoord, alles wat je over je weken aanduidde en elke instelling die op deze telefoon staat. Dit kan niet ongedaan gemaakt worden. Toegang tot de Gezondheid-app wordt door iOS beheerd, in de Gezondheid-app of in Instellingen.",
                       "Efface toutes les réponses, tout ce que tu as indiqué sur tes semaines et tous les réglages stockés sur ce téléphone. Cette action est définitive. L'accès à l'app Santé est géré par iOS, dans l'app Santé ou dans Réglages."),
        .deleteButton: t("Delete my data", "Wis mijn gegevens", "Supprimer mes données"),
        .deleteConfirm: t("Delete everything on this phone?", "Alles op deze telefoon wissen?", "Tout supprimer sur ce téléphone ?"),
        .deleteYes: t("Yes, delete", "Ja, wissen", "Oui, supprimer"),
        .deleteCancel: t("Keep my data", "Bewaar mijn gegevens", "Garder mes données"),
        .deleteDone: t("Done. Everything stored on this phone has been deleted.",
                       "Klaar. Alles wat op deze telefoon stond, is gewist.",
                       "C'est fait. Tout ce qui était stocké sur ce téléphone a été supprimé."),
        .deleteFailed: t("Your data could not be deleted. Nothing has been removed. Please try again.",
                         "Je gegevens konden niet gewist worden. Er is niets verwijderd. Probeer het opnieuw.",
                         "Tes données n'ont pas pu être supprimées. Rien n'a été retiré. Réessaie."),
        .version: t("Version %@", "Versie %@", "Version %@"),

        // Apple Health (optional). Numbers only, next to the person's own usual. No judgement words.
        .healthHeading: t("Apple Health (optional)", "Gezondheid-app (optioneel)", "App Santé (facultatif)"),
        .healthIntro: t("If you choose, CalmCampus reads your sleep, activity, time in daylight, mindful minutes, heart rate and State of Mind from Apple Health and shows them next to your own usual week. This stays on this iPhone and nothing is sent anywhere. CalmCampus never writes to Health.",
                        "Als jij dat kiest, leest CalmCampus je slaap, activiteit, tijd in daglicht, mindfulminuten, hartslag en gemoedstoestand uit de Gezondheid-app en toont ze naast je eigen gewoonlijke week. Dat blijft op deze iPhone en er wordt niets verstuurd. CalmCampus schrijft nooit iets in Gezondheid.",
                        "Si tu le choisis, CalmCampus lit ton sommeil, ton activité, ton temps à la lumière du jour, tes minutes de pleine conscience, ton rythme cardiaque et ton état d'esprit dans l'app Santé et les montre à côté de ta semaine habituelle. Cela reste sur cet iPhone et rien n'est envoyé nulle part. CalmCampus n'écrit jamais dans Santé."),
        .healthCardIntro: t("If you choose, CalmCampus shows your sleep, activity, time in daylight, mindful minutes, heart rate and State of Mind from Apple Health next to your own usual week. It only reads them, on this iPhone, and nothing is sent anywhere.",
                            "Als jij dat kiest, toont CalmCampus je slaap, activiteit, tijd in daglicht, mindfulminuten, hartslag en gemoedstoestand uit de Gezondheid-app naast je eigen gewoonlijke week. Het leest ze alleen, op deze iPhone, en er wordt niets verstuurd.",
                            "Si tu le choisis, CalmCampus montre ton sommeil, ton activité, ton temps à la lumière du jour, tes minutes de pleine conscience, ton rythme cardiaque et ton état d'esprit, depuis l'app Santé, à côté de ta semaine habituelle. Il les lit seulement, sur cet iPhone, et rien n'est envoyé nulle part."),
        .healthScreenTime: t("Screen time is planned.", "Schermtijd is gepland.", "Le temps d'écran est prévu."),
        .healthConnect: t("Connect Apple Health (optional)", "Koppel de Gezondheid-app (optioneel)", "Connecter l'app Santé (facultatif)"),
        .healthHide: t("Stop showing Apple Health", "Gezondheid-app niet meer tonen", "Ne plus afficher l'app Santé"),
        .healthAccessNote: t("You can change or switch off access at any time in the Health app or in Settings, Privacy and Security, Health.",
                             "Je kunt de toegang altijd wijzigen of uitzetten in de Gezondheid-app of in Instellingen, Privacy en beveiliging, Gezondheid.",
                             "Tu peux modifier ou couper l'accès à tout moment dans l'app Santé ou dans Réglages, Confidentialité et sécurité, Santé."),
        .healthWeekTitle: t("Your past 7 days", "Je voorbije 7 dagen", "Tes 7 derniers jours"),
        .healthSleepLine: t("Sleep: about %@ a night", "Slaap: ongeveer %@ per nacht", "Sommeil : environ %@ par nuit"),
        .healthStepsLine: t("Steps: about %@ a day", "Stappen: ongeveer %@ per dag", "Pas : environ %@ par jour"),
        .healthHoursMinutes: t("%d h %02d min", "%d u %02d min", "%d h %02d min"),
        .healthUsualLine: t("Your usual: about %@", "Gewoonlijk: ongeveer %@", "D'habitude : environ %@"),
        .healthLower: t("Lower than your usual", "Lager dan gewoonlijk", "Plus bas que d'habitude"),
        .healthAbout: t("About your usual", "Ongeveer zoals gewoonlijk", "À peu près comme d'habitude"),
        .healthHigher: t("Higher than your usual", "Hoger dan gewoonlijk", "Plus haut que d'habitude"),
        .healthNotEnough: t("Not enough days yet to compare with your usual.",
                            "Nog niet genoeg dagen om te vergelijken met wat gewoonlijk is voor jou.",
                            "Pas encore assez de jours pour comparer avec ton habitude."),
        .healthShownHere: t("Shown only here, on this phone. It does not change your check-in result.",
                            "Alleen hier getoond, op deze telefoon. Het verandert niets aan het resultaat van je check-in.",
                            "Affiché uniquement ici, sur ce téléphone. Cela ne change pas le résultat de ton bilan."),
        .healthLoading: t("Reading from Apple Health", "Gegevens lezen uit de Gezondheid-app", "Lecture depuis l'app Santé"),
        .healthNoData: t("No Apple Health data to show. This can mean Apple Health has none for the past days, or that access is switched off. You can change access in the Health app or in Settings, Privacy and Security, Health. The rest of the app works the same.",
                         "Geen gegevens uit de Gezondheid-app om te tonen. Misschien heeft de Gezondheid-app er geen voor de voorbije dagen, of staat de toegang uit. Je kunt de toegang wijzigen in de Gezondheid-app of in Instellingen, Privacy en beveiliging, Gezondheid. De rest van de app werkt gewoon.",
                         "Aucune donnée de l'app Santé à afficher. Cela peut vouloir dire que l'app Santé n'en a pas pour les derniers jours, ou que l'accès est coupé. Tu peux modifier l'accès dans l'app Santé ou dans Réglages, Confidentialité et sécurité, Santé. Le reste de l'application fonctionne de la même façon."),
        .healthUnavailable: t("Apple Health is not available on this device. The rest of the app works the same.",
                              "De Gezondheid-app is niet beschikbaar op dit toestel. De rest van de app werkt gewoon.",
                              "L'app Santé n'est pas disponible sur cet appareil. Le reste de l'application fonctionne de la même façon."),
        .healthRegularityLine: t("Sleep regularity: your sleep times moved about %@ from one night to the next",
                                 "Slaapregelmaat: je slaaptijden verschoven ongeveer %@ van de ene nacht op de andere",
                                 "Régularité du sommeil : tes heures de sommeil se sont décalées d'environ %@ d'une nuit à l'autre"),
        .healthExerciseLine: t("Exercise: about %@ a day", "Training: ongeveer %@ per dag", "Exercice : environ %@ par jour"),
        .healthDaylightLine: t("Time in daylight: about %@ a day", "Tijd in daglicht: ongeveer %@ per dag", "Temps à la lumière du jour : environ %@ par jour"),
        .healthMindfulLine: t("Mindful minutes: about %@ on days with a session", "Mindfulminuten: ongeveer %@ op dagen met een sessie",
                              "Pleine conscience : environ %@ les jours avec une séance"),
        .healthRestingLine: t("Resting heart rate: about %@", "Hartslag in rust: ongeveer %@", "Rythme cardiaque au repos : environ %@"),
        .healthVariabilityLine: t("Heart rate variability: about %@", "Hartslagvariabiliteit: ongeveer %@", "Variabilité du rythme cardiaque : environ %@"),
        .healthMoodLine: t("State of Mind you logged: mostly %@", "Gemoedstoestand die je noteerde: vooral %@", "État d'esprit noté : surtout %@"),
        .healthMinutes: t("%@ min", "%@ min", "%@ min"),
        .healthBeatsPerMinute: t("%@ beats a minute", "%@ slagen per minuut", "%@ battements par minute"),
        .healthMilliseconds: t("%@ ms", "%@ ms", "%@ ms"),
        .healthMoodUsualLine: t("Your usual: %@", "Gewoonlijk: %@", "D'habitude : %@"),
        .healthMoodLower: t("Less pleasant than your usual", "Minder aangenaam dan gewoonlijk", "Moins agréable que d'habitude"),
        .healthMoodHigher: t("More pleasant than your usual", "Aangenamer dan gewoonlijk", "Plus agréable que d'habitude"),
        .healthRegularityLower: t("Moved less than your usual", "Minder verschoven dan gewoonlijk", "Moins décalé que d'habitude"),
        .healthRegularityHigher: t("Moved more than your usual", "Meer verschoven dan gewoonlijk", "Plus décalé que d'habitude"),
        .healthMood1: t("very unpleasant", "zeer onaangenaam", "très désagréable"),
        .healthMood2: t("unpleasant", "onaangenaam", "désagréable"),
        .healthMood3: t("slightly unpleasant", "enigszins onaangenaam", "légèrement désagréable"),
        .healthMood4: t("neutral", "neutraal", "neutre"),
        .healthMood5: t("slightly pleasant", "enigszins aangenaam", "légèrement agréable"),
        .healthMood6: t("pleasant", "aangenaam", "agréable"),
        .healthMood7: t("very pleasant", "zeer aangenaam", "très agréable"),
        .healthNameSleep: t("Sleep", "Slaap", "Sommeil"),
        .healthNameRegularity: t("Sleep regularity", "Slaapregelmaat", "Régularité du sommeil"),
        .healthNameSteps: t("Steps", "Stappen", "Pas"),
        .healthNameExercise: t("Exercise", "Training", "Exercice"),
        .healthNameDaylight: t("Time in daylight", "Tijd in daglicht", "Lumière du jour"),
        .healthNameMindful: t("Mindful minutes", "Mindfulminuten", "Pleine conscience"),
        .healthNameResting: t("Resting heart rate", "Hartslag in rust", "Rythme cardiaque au repos"),
        .healthNameVariability: t("Heart rate variability", "Hartslagvariabiliteit", "Variabilité du rythme cardiaque"),
        .healthNameMood: t("State of Mind", "Gemoedstoestand", "État d'esprit"),
        .healthPerNight: t("a night", "per nacht", "par nuit"),
        .healthNightToNight: t("shift from night to night", "verschuiving van nacht tot nacht", "décalage d'une nuit à l'autre"),
        .healthPerDay: t("a day", "per dag", "par jour"),
        .healthPerSession: t("on days with a session", "op dagen met een sessie", "les jours avec une séance"),
        .healthOnAverage: t("on average", "gemiddeld", "en moyenne"),
        .healthShownOnCheckin: t("Connected. Your past 7 days are on the Check-in tab.",
                                 "Gekoppeld. Je voorbije 7 dagen staan op het tabblad Check-in.",
                                 "Connectée. Tes 7 derniers jours sont dans l'onglet Bilan."),
        .languageAndCountryHeading: t("Language and country", "Taal en land", "Langue et pays"),
        .healthWeekRange: t("Daily averages from %@ to %@", "Daggemiddelden van %@ tot %@", "Moyennes par jour du %@ au %@"),

        // What shaped the week: one optional step after the four questions. Never part of the result.
        .tagsTitle: t("Anything that shaped this week?", "Heeft iets je week bepaald?", "Quelque chose a marqué ta semaine ?"),
        .tagsLead: t("Optional. Pick any that fit. It is not part of your result, and it stays on this phone, next to this week.",
                     "Optioneel. Kies wat past. Het hoort niet bij je resultaat en blijft op deze telefoon, bij deze week.",
                     "Facultatif. Choisis ce qui correspond. Cela ne fait pas partie de ton résultat et reste sur ce téléphone, avec cette semaine."),
        .tagsDone: t("Done", "Klaar", "Terminé"),
        .tagsSkip: t("Skip this step", "Deze stap overslaan", "Passer cette étape"),
        .tagsOptional: t("Optional", "Optioneel", "Facultatif"),
        .tagsHeading: t("What shaped this week", "Wat je week bepaalde", "Ce qui a marqué ta semaine"),
        .tagsMarked: t("You marked: %@", "Je duidde aan: %@", "Tu as indiqué : %@"),
        .tagExams: t("Exams or deadlines", "Examens of deadlines", "Examens ou échéances"),
        .tagIll: t("Feeling ill", "Ziek", "Malade"),
        .tagTravelled: t("Travelled", "Op reis", "En voyage"),
        .tagSocial: t("A big social event", "Een groot sociaal evenement", "Un grand événement social"),
        .tagNothing: t("Nothing special", "Niets bijzonders", "Rien de spécial"),

        // Day length in the chosen country, from the date. Explains, never judges.
        .dayLengthShorter: t("Day length in %1$@: about %2$@ now, %3$@ shorter than four weeks ago.",
                             "Daglengte in %1$@: nu ongeveer %2$@, %3$@ korter dan vier weken geleden.",
                             "Durée du jour (%1$@) : environ %2$@ en ce moment, %3$@ de moins qu'il y a quatre semaines."),
        .dayLengthLonger: t("Day length in %1$@: about %2$@ now, %3$@ longer than four weeks ago.",
                            "Daglengte in %1$@: nu ongeveer %2$@, %3$@ langer dan vier weken geleden.",
                            "Durée du jour (%1$@) : environ %2$@ en ce moment, %3$@ de plus qu'il y a quatre semaines."),
        .dayLengthSame: t("Day length in %1$@: about %2$@ now, about the same as four weeks ago.",
                          "Daglengte in %1$@: nu ongeveer %2$@, ongeveer zoals vier weken geleden.",
                          "Durée du jour (%1$@) : environ %2$@ en ce moment, à peu près comme il y a quatre semaines."),
    ]
}

extension ResultLevel {
    var pill: S { switch self { case .steady: .steadyPill; case .notice: .noticePill; case .support: .supportPill; case .care: .carePill } }
    var title: S { switch self { case .steady: .steadyTitle; case .notice: .noticeTitle; case .support: .supportTitle; case .care: .careTitle } }
    var body: S { switch self { case .steady: .steadyBody; case .notice: .noticeBody; case .support: .supportBody; case .care: .careBody } }
}

extension WeeklyQuestions {
    static func prompt(_ id: String) -> S {
        switch id {
        case "sleep": .qSleep
        case "planning": .qPlanning
        case "energy": .qEnergy
        default: .qConnection
        }
    }

    static func noticed(_ id: String) -> S {
        switch id {
        case "sleep": .noticedSleep
        case "planning": .noticedPlanning
        case "energy": .noticedEnergy
        default: .noticedConnection
        }
    }
}
