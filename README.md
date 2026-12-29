# DucatoLevel Mobile iOS V0.1.2 — utviklingsutkast
Separat SwiftUI-prosjekt for iOS 16+. Basert på Android V0.2.7. Android og ESP32 er ikke endret.

## Windows / Codemagic
Pakk ut ZIP. Opprett privat GitHub-repository og last opp innholdet i prosjektmappen (project.yml og codemagic.yaml skal ligge i roten). Koble repository til Codemagic, velg YAML-workflow ios-check og start bygg. XcodeGen genererer .xcodeproj på Mac i skyen. Workflow bygger usignert .app, ikke installerbar IPA. For TestFlight må Apple Developer-medlemskap, App Store Connect-app, distribusjonssertifikat og provisioning settes opp; deretter må signert archive/export og publisering konfigureres. Bundle ID kan måtte endres til en unik ID. Ikke legg nøkler i repository.

## Før fysisk bruk
Velg ESP32 i Connect. Bekreft parkert, kontroller monteringsretning (+Z opp), kalibrer på verifisert vannrett underlag, og kontroller fortegn med kjent helning før Directions verified aktiveres. Mål akselavstand og sporvidde. Kalibrering lagres lokalt på iPhone. Kontroller at tap av BLE fjerner målinger, og at lyd stopper. Bruk bare parkert; høydeberegning er et estimat, ikke en instruks om å løfte kjøretøyet. Test separat med nettbrett tilkoblet; fastvaren avgjør om flere klienter støttes.

## Begrensninger
Ikke kompilert med Apple SDK eller fysisk testet. Grafikk og layout er en SwiftUI-tilpasning, ikke pikselidentisk Android-port. Ingen signert IPA. Oversettelser og layout må gjennomgås på iPhone. BLE-reconnect og lyd må verifiseres. Originalt atlas og neon-bakgrunn er gjenbrukt, ikon er nytegnet i samme stil.

V0.1.2: Kortere modusnavn ASSISTENT på alle seks språk.
