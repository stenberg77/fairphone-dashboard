# Begäran om kalenderbehörighet – Fairphone Dashboard

App: `se.fairphone.dashboard`
Version: `0.3.3`
Målplattform: Ubuntu Touch 24.04-2.x (Fairphone 5)
Begärd AppArmor-policy: `calendar`

## Varför behövs behörigheten?

Dashboardens huvudfunktion är att visa kommande kalenderhändelser och lyfta fram kalenderpåminnelser som passerat men ännu inte kvitterats i dashboarden. Utan åtkomst till kalenderbackendens händelser och påminnelsedetaljer visas kalenderpanelen tom och påminnelsefunktionen kan inte utföra sitt avsedda arbete.

## Avsedd användning

- Läsa kalenderhändelser för att visa datum, tid och rubrik i dashboarden.
- Läsa påminnelsedetaljer kopplade till händelser för att beräkna när dashboarden ska visa en passerad påminnelse.
- Visa data lokalt på användarens egen enhet.

## Begränsningar

- Appen behöver inte skapa, ändra eller radera kalenderhändelser.
- Appen behöver inte ändra kalenderkonton eller synkroniseringsinställningar.
- Appen skickar inte kalenderinnehåll till någon server. Nätverksåtkomst används separat för väderdata från Open-Meteo.
- Kvitteringar gäller endast dashboardens lokala påminnelselista; de kvitterar inte eller ändrar systemets ursprungliga kalenderalarm.

## Varför reserverad policy behövs

UBports dokumentation anger att `calendar` är reserverad eftersom den ger åtkomst till kalender- och alarm-API:er i Evolution Data Server och till sync-monitor. Appen begär därför inte gruppen som en genväg för allmän åtkomst, utan för den uttryckliga kärnfunktionen att visa användarens kalender och påminnelser. Vi ber om manuell granskning av denna användning.

## Teknisk notering

`apparmor.json` deklarerar `calendar` tillsammans med `networking`. Detta är en begäran i paketets policydeklaration, inte ett påstående om att behörigheten redan har godkänts eller installerats av systemet.
