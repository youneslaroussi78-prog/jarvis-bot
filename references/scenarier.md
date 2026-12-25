# Scenariobibliotek: vad händer om … (YL 2026-12-25)

YL: "Den ska lära sig från alla data som finns i världen om trading … tänka outside the box. Ett ex under covid så stod alla plan på marken, det innebär att alla städföretag som hade kontrakt för att städa alla plan gick väldigt dåligt på börsen … vad händer om x händer … vilka aktier eller bolag blir då intressanta."

Biblioteket är en startpunkt, inte en facitlista. Morgonscannen jämför dagens nyheter med scenarierna, bygger egna följdkedjor (även för händelser som inte finns här) och skriver dem i `data/teman/teman.json`. Kortnamn i parentes är Yahoo-symboler; kontrollera alltid att bolaget fortfarande har exponeringen innan en idé skrivs.

## Så tänker Jarvis i kedjor

1. **Första ordningen** är det alla ser (flyget stannar → flygbolagen faller). Den prisas in inom timmar. Där finns sällan något kvar att hämta.
2. **Andra ordningen** är leverantörer, kunder, konkurrenter och substitut (flygplansstädning, flygplatsmat, motortillverkare som får betalt per flygtimme). Den prisas in under dagar till veckor. Där ligger fördelen.
3. **Tredje ordningen** är beteenden och kapital som flyttar (hemarbete → hemkontorsmöbler, videomöten; räntor → fastighetsbolagens refinansiering). Den tar månader och är osäkrast.

Frågor att ställa för varje händelse:
- **Vems intäkter slutar komma?** Följ pengarna bakåt: vem fakturerade den som nu tappar. Bolag som får betalt per användning (per flygtimme, per transaktion, per ton) slås hårdast.
- **Vem får kunderna i stället?** Substitut och konkurrenter.
- **Vilken insatsvara blir dyr eller billig?** Vem köper den, vem säljer den, vem kan inte föra över kostnaden.
- **Vem har skulder som ska omsättas?** Räntor och kreditstress slår mot de belånade först.
- **Hur stor är exponeringen?** Ett bolag med 80 % av intäkterna från det drabbade området är en idé; 10 % är brus. Skriv exponeringen i idén.
- **Vad är redan inprisat?** Har aktien redan rört sig 30 % är kedjan troligen känd. Leta längre ut i kedjan.
- **Vad gör att idén är fel?** Skriv invalideringen: vad i nyheterna eller grafen som visar att kedjan inte håller.

Tidsregel: idén kommer från kedjan, men grafen avgör när (teman.ps1 kräver utbrott ur 20-dagarsrangen i temats riktning med trenden på rätt sida). Att ha rätt för tidigt kostar lika mycket som att ha fel.

---

## 1. Pandemi eller reseförbud
- **Tecken:** nytt virus som sprids mellan länder, WHO-larm, länder stänger gränser, flygbolag ställer in.
- **Första ordningen, ned:** flygbolag (DAL, UAL, LHA.DE, AF.PA), kryssning (CCL, RCL), hotell (MAR, HLT), resebyråer (BKNG, EXPE).
- **Andra ordningen, ned:** motortillverkare som får betalt per flygtimme (RR.L, MTX.DE), flygplansleasing (AER), flygplatsoperatörer (ADP.PA, FHZN.SW), flygbränsle och raffinaderier, städ- och servicebolag med flygkontrakt (ABM), flygplatsmat, flygplanstillverkare (AIR.PA, BA).
- **Andra ordningen, upp:** videomöten och molntjänster (ZM, MSFT), e-handel (AMZN), rengöring och desinfektion (CLX), vaccin och diagnostik (MRNA, BNTX), spel (EVO.ST, EA), hemträning.
- **Tredje ordningen:** hemkontor (LOGN.SW), byggvaruhandel och renovering (HD), begagnade bilar när kollektivtrafiken undviks; kontorsfastigheter ned.
- **Historik:** feb–mars 2020: flygbolag −60 till −70 %, RR.L −70 %, ZM +300 % på ett år.
- **Fallgrop:** återöppningen vänder allt snabbt (nov 2020, vaccinbeskedet: flyg +20 % på en dag, ZM −17 %).

## 2. Oljepriset rusar (krig i Mellanöstern, OPEC-neddragning, stängt sund)
- **Tecken:** Brent upp mer än 10 % på en vecka, attacker mot tankfartyg eller anläggningar, OPEC+ sänker produktionen.
- **Första ordningen, upp:** oljebolag (XOM, CVX, EQNR.OL, SHEL.L, AKRBP.OL), olja (CL=F, BZ=F).
- **Andra ordningen, upp:** tankrederier (FRO, DHT, INSW), oljeservice (SLB, HAL), kanadensisk oljesand (SU, CNQ).
- **Andra ordningen, ned:** flygbolag, kemi med olja som insatsvara (BAS.DE), transport och logistik, konsumentbolag med tunna marginaler.
- **Tredje ordningen:** elbilar och förnybart får medvind (TSLA, VWS.CO), inflationen upp → räntor upp (se 4).
- **Historik:** 2022: XOM +80 %, flyg ned; tankrater rekord efter sanktioner mot rysk olja.
- **Fallgrop:** utbudschocker blåser ofta över på veckor; köp inte toppen efter en rusning.

## 3. Oljepriset kollapsar (efterfrågan rasar eller priskrig)
- **Upp:** flygbolag, kemi, transport, konsument. **Ned:** oljebolag, oljeservice, länder och valutor som lever på olja (NOK svagare → norska exportörer gynnas).
- **Andra ordningen:** högavkastande obligationer i energisektorn, banker med energilån (Texas, Norge).
- **Historik:** mars–april 2020 (WTI negativt), 2014–2015 (OPEC priskrig).

## 4. Räntorna stiger snabbt (inflation, hård centralbank)
- **Tecken:** KPI över förväntan flera månader i rad, centralbanker höjer mer än väntat, 10-årsräntan upp kraftigt.
- **Ned:** fastighetsbolag med stora lån (SBB-B.ST, CAST.ST, BALD-B.ST, VNA.DE), tillväxtbolag utan vinst (ARKK), bostadsbyggare (DHI, LEN, JM.ST), kraftbolag med skulder.
- **Upp:** banker som tjänar på räntenettot (JPM, SEB-A.ST, SHB-A.ST, SWED-A.ST, NDA-SE.ST), försäkringsbolag, dollarn.
- **Andra ordningen:** byggmaterial och möbler (KGF.L, ned), kreditkort och konsumtionslån (förluster med fördröjning), fastighetsbolagens obligationer (refinansieringsrisk).
- **Historik:** 2022: svenska fastighetsbolag −50 till −80 %, SBB nästan kollaps 2023; bankerna gick bättre än börsen.

## 5. Räntorna sjunker (centralbanker sänker, recession nära)
- **Upp:** fastighetsbolag, småbolag (IWM), bostadsbyggare, guld (GC=F), tillväxtbolag.
- **Ned:** banker (räntenettot krymper), försäkringsbolag med räntebärande portföljer gynnas mindre.
- **Fallgrop:** sänker de för att en recession kommer går cykliska bolag ned trots lägre räntor.

## 6. Krig i Europa eller stor geopolitisk konflikt
- **Upp:** försvar (RHM.DE, SAAB-B.ST, KOG.OL, BA.L, LMT, HAG.DE, CHG.L), gas och LNG (EQNR.OL, LNG), gödsel (YAR.OL, NTR, CF), vete (ZW=F), guld.
- **Ned:** energiintensiv industri i Europa (BAS.DE), bolag med stor försäljning i konfliktområdet, europeiska konsumentbolag, flygbolag (luftrum stängs).
- **Andra ordningen:** cybersäkerhet (CRWD, PANW), ammunition och sprängämnen, satellitkommunikation, beredskapslager.
- **Historik:** feb 2022: RHM.DE +100 % på några veckor, SAAB +70 %; europeiska gaspriser ×10.

## 7. Gaspriset i Europa rusar
- **Upp:** gasproducenter (EQNR.OL), LNG-export (LNG), kärnkraft och vattenkraft (FORTUM.HE nyanserat).
- **Ned:** kemi och gödsel i Europa (BAS.DE, YAR.OL drog ned produktionen), stål och aluminium (SSAB-B.ST, NHY.OL), papper (SCA-B.ST, HOLM-B.ST), elintensiv industri.
- **Andra ordningen:** amerikanska gödsel- och kemibolag med billig gas vinner marknadsandelar (CF, DOW).

## 8. Tullar och handelskrig (USA–Kina, USA–EU)
- **Ned:** exportörer till det land som inför tullar (bilar: VOLV-B.ST, BMW.DE, VOW3.DE; lyx: MC.PA), bolag med tillverkning i Kina som säljer i USA (AAPL, NKE), halvledare med exportförbud (ASML.AS, NVDA, AMAT), sojabönor (ADM, ZS=F).
- **Upp:** inhemska producenter som skyddas (NUE, CLF), bolag som flyttar produktion till Mexiko, Indien och Vietnam, logistik in i USA före tullstart (lager byggs).
- **Andra ordningen:** hamnar och containerfrakt först upp (förköp) och sedan ned; motåtgärder slår mot amerikanska jordbruksexportörer.
- **Historik:** 2018–2019 och 2025: tullbesked flyttade bilaktier och halvledare 5–10 % på dagar.

## 9. AI-boom och datacenter
- **Första ordningen, upp:** chip (NVDA, AMD, TSM, AVGO).
- **Andra ordningen, upp:** el till datacenter (VST, CEG kärnkraft, NEE), kylning och elsystem (VRT, ETN, ABBN.SW, SU.PA), minnen (MU), koppar (FCX, BOL.ST, HG=F), uran (CCJ), gasturbiner (GEV, ENR.DE), nätutbyggnad och transformatorer.
- **Andra ordningen, ned:** bolag vars tjänst AI kan ersätta: kundtjänst och callcenter (CNXC, TEP.PA), läxhjälp (CHGG föll ~50 % på en dag 2023), översättning, bildbyråer.
- **Tredje ordningen:** elpriset upp där datacenter byggs; vatten.
- **Fallgrop:** när förväntningarna är för höga räcker en svagare prognos för stora fall (jan 2025 DeepSeek: NVDA −17 % på en dag; kraftbolagen föll med).

## 10. Extremväder, torka eller skördekris
- **Tecken:** El Niño eller La Niña, torka i Brasilien, Västafrika eller USA:s majsbälte, låga flodnivåer.
- **Upp:** råvaran (kaffe KC=F, kakao CC=F, socker SB=F, vete ZW=F, majs ZC=F), gödsel och utsäde, producenter i andra regioner.
- **Ned:** de som köper råvaran och inte kan höja priset (choklad: HSY, BARN.SW, LISN.SW; kaffekedjor: SBUX; livsmedel), försäkringsbolag efter katastrofer på kort sikt.
- **Andra ordningen:** låg vattennivå i Rhen → pråmar lastar mindre → BAS.DE och tysk industri; torka i Norden → vattenkraft och elpris upp; stormar i USA → raffinaderier och återuppbyggnad (HD, LOW).
- **Historik:** kakao 2024 ×3, HSY och Barry Callebaut pressade; kaffe 2024–2025 rekord.

## 11. Bankkris eller finansiell stress
- **Tecken:** bank tappar inlåning, obligationsförluster, CDS-priser rusar, centralbank stödköper.
- **Ned:** regionala banker (KRE), kommersiella fastigheter, belånade bolag, riskkapital.
- **Upp:** storbanker som får inlåningen (JPM), guld, statsobligationer, ibland bitcoin (mars 2023 +40 %).
- **Historik:** mars 2023: SVB och Credit Suisse; regionalbanker −30 %.

## 12. Fraktchock (Suezkanalen eller Röda havet stängt, hamnstrejk)
- **Upp:** containerrederier (MAERSK-B.CO, HLAG.DE, ZIM), tankrederier, flygfrakt och speditörer (DSV.CO, KNIN.SW).
- **Ned:** detaljhandel med varor från Asien och tunna marginaler, europeisk industri med just-in-time-leveranser.
- **Historik:** Röda havet dec 2023–2024: fraktpriser ×3, MAERSK +50 %; Ever Given mars 2021.

## 13. Komponentbrist (halvledare, sällsynta jordartsmetaller)
- **Ned:** biltillverkare (F, GM, STLA, VOLCAR-B.ST), elektronik.
- **Upp:** chipmakare med prissättningsmakt (NXPI, IFX.DE, STMPA.PA), begagnade bilar och bilhandlare (KMX, CVNA) när nya bilar inte levereras.
- **Historik:** 2021: begagnade bilar +40 % i pris i USA, CVNA ×3.

## 14. Läkemedelsgenombrott (exempel: viktminskning med GLP-1)
- **Upp:** tillverkarna (NVO, LLY), deras leverantörer (fyllning av sprutor, nålar).
- **Andra ordningen, ned:** behandlingar av följdsjukdomar (sömnapné RMD, dialys DVA föll kraftigt aug 2023), snacks och godis (MDLZ, HSY), viktkonsulter (WW), fetmakirurgi.
- **Tredje ordningen:** kläder i mindre storlekar, flygbolag sparar bränsle, försäkringsbolag.
- **Fallgrop:** marknaden överdriver ofta andra ordningen; RMD återhämtade sig när data visade fortsatt efterfrågan.

## 15. Kronan eller dollarn rör sig kraftigt
- **Svag krona:** svenska exportörer vinner (VOLV-B.ST, ATCO-A.ST, SAND.ST, ERIC-B.ST, SKF-B.ST), importörer förlorar (CLAS-B.ST, AXFO.ST, BILI-A.ST).
- **Stark krona:** omvänt. **Stark dollar:** råvaror och tillväxtmarknader pressas, amerikanska multinationella bolag får sämre vinst i dollar.

## 16. Krypto: regler, ETF eller stor konkurs
- **Positivt besked (ETF godkänd, vänlig lag):** BTC-USD, ETH-USD, börser och mäklare (COIN, HOOD), bolag med bitcoin i balansräkningen (MSTR), gruvbolag (MARA, RIOT).
- **Negativt (konkurs, förbud, hack):** omvänt, och smittan når andra plattformar (FTX nov 2022: BTC −25 %, SOL −60 %).

## 17. Stort IT-avbrott eller cyberattack
- **Ned:** det drabbade bolaget (CRWD −30 % juli 2024), kunder med driftstopp (flyg: DAL).
- **Upp:** konkurrenter (S, PANW), konsulter och försäkring mot cyberrisk.

## 18. Val och politiskt skifte
- **Följ vallöften:** skatter, tullar, försvar, energi och reglering. Vinnare och förlorare prisas ofta in redan före valet, och det mesta av rörelsen kommer dagen efter.
- **Historik:** USA nov 2024: banker, småbolag och bitcoin upp, förnybart (ENPH) ned.

---

## Lägg till nya scenarier
När en händelse inte passar något scenario: bygg kedjan ändå i temat, och när temat stängs (efter facit) skriv en kort lärdom i `data/teman/lardomar.md` (morgonscannen och kvällsscannen läser den). Biblioteket ändras bara från YL:s dator.
