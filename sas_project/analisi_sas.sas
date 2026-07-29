/***********************
  FASE 1 - RACCOLTA DEI DATI
  Dataset: Indagine ISTAT "Integrazione delle seconde generazioni 2023"
  (alunni 11-19 anni figli di immigrati, 39.214 record, 184 variabili)
  Fonte: file MICRODATI/INTEG2GEN_Microdati_2023.txt, già convertito
  in formato Excel (.xlsx) per comodità di importazione in SAS.
**********************/

/* Libreria permanente dove salvare i dataset SAS del progetto */
libname in "/home/u64488946/progetto_esplorazione";

/* Importo il file excel ottenuto dalla conversione del txt originale.
   getnames=yes perché la prima riga contiene i nomi delle variabili
   (progr, sesso, citt7, reg, ecc.) */
proc import datafile="/home/u64488946/progetto_esplorazione/microdati.xlsx"
    out=in.integ2gen
    dbms=xlsx
    replace;
   	getnames=yes;
run;

/* Prima occhiata al dataset: numero di osservazioni, variabili,
   tipo e lunghezza di ciascuna. Il numero di osservazioni si legge
   nella sezione "Data Set Attributes" della proc contents (deve
   essere  39.214) */
title "Struttura del dataset INTEG2GEN (variabili, tipo, lunghezza)";
proc contents data=in.integ2gen;
run;
title;

/* Controllo semplice: stampo le prime 10 osservazioni per vedere
   subito se l'importazione ha letto correttamente i dati */
title "Prime 10 osservazioni del dataset INTEG2GEN";
proc print data=in.integ2gen (obs=10);
run;
title;





























/***********************
  FASE 2 - ESPLORAZIONE DEI DATI
  Obiettivo: capire la struttura del dataset, verificare la qualità
  dei dati (duplicati, tipi di variabile, valori anomali) ed
  esplorare TUTTE le sezioni del questionario (anagrafica/famiglia,
  scuola, cittadinanza, relazioni sociali, tempo libero, progetti
  futuri, opinioni di genere), per individuare le variabili di
  interesse e i problemi da risolvere nella fase 3.

  IMPORTANTE: in questa fase NON definisco formati né etichette
  delle modalità (es. 1='Maschio'): è un'attività di pulizia/
  preparazione dei dati, quindi la lascio tutta alla Fase 3. Qui mi
  limito a guardare i dati così come sono (con i codici numerici
  grezzi), aiutandomi con i commenti per interpretarli.
**********************/



/* 2.1 - Struttura completa del dataset: nomi, tipo e lunghezza di
   TUTTE le variabili. Guardando la colonna "Type" si nota subito
   che alcune variabili che dovrebbero essere numeriche (es. "gen")
   sono invece di tipo Char (testo): è il problema più importante
   da segnare per la Fase 3. La causa, come vedremo più avanti, è
   che alcune celle del file excel hanno uno spazio vuoto invece di
   un numero (sono missing "strutturali" dovuti ai salti del
   questionario) */
title "Struttura del dataset INTEG2GEN: elenco di tutte le variabili (controllare la colonna Tipo)";
proc contents data=in.integ2gen varnum;
run;
title;

/* 2.2 - Visione di un campione di osservazioni con TUTTE le
   variabili, per farsi un'idea complessiva del contenuto del file */
title "Prime 10 osservazioni del dataset INTEG2GEN (tutte le variabili)";
proc print data=in.integ2gen (obs=10);
run;
title;

/* 2.3 - Verifica unicità dell'identificativo "progr" (progressivo
   del rispondente): se non ci sono duplicati, ogni riga rappresenta
   un individuo univoco. proc sort con nodupkey + dupout mette da
   parte in "duplicati" eventuali righe ripetute sullo stesso progr:
   se la tabella risulta vuota, non ci sono duplicati */
proc sort data=in.integ2gen out=check_dup nodupkey dupout=duplicati;
    by progr;
run;

title "Controllo duplicati: rispondenti con lo stesso identificativo (progr) - dovrebbe essere vuota";
proc print data=duplicati;
run;
title;

/***********************
  Esplorazione per sezione del questionario. Uso i codici numerici
  grezzi (senza formati) e spiego nei commenti il significato delle
  modalità più importanti, così la tabella resta comprensibile.
**********************/

/* 2.4 - Sezione A "Chi sei": genere (1=Maschio, 2=Femmina),
   cittadinanza (1=Italiano, 2=Straniero), generazione migratoria
   (0=nato in Italia, 1-3=arrivato a età diverse), classe di età
   (1=11-13 anni, 2=14-19 anni), ripartizione geografica (1=Nord-
   Ovest, 2=Nord-Est, 3=Centro, 4=Sud e Isole), condizione economica
   familiare (1=Per niente buona,2=Non molto buona,3=Sufficientemente buona, 4=Molto buona).
   "gen" qui appare come testo: tra i suoi valori, oltre a 0/1/2/3,
   ci sarà anche uno spazio vuoto " " (i missing strutturali) */
title "Sezione A - Genere, cittadinanza, generazione migratoria, area geografica, condizione economica";
proc freq data=in.integ2gen;
    tables sesso cittad gen cleta rip a11 / missing;
run;
title;
/* RISULTATO: campione equilibrato per genere (51,6% maschi, 48,4%
   femmine); il 58% ha già la cittadinanza italiana, il 42% è ancora
   straniero; il 44,5% ha 11-13 anni e il 55,5% ha 14-19 anni; il
   campione è più concentrato al Sud e Isole (31,5%) e meno al Nord-
   Ovest (20,1%); la maggioranza (70,4%) descrive la propria
   condizione economica familiare come "sufficientemente buona".
   "gen" ha il 58% di missing: corrisponde esattamente alla quota di
   chi ha già la cittadinanza italiana (cittad=1), quindi non è un
   errore di rilevazione ma un missing strutturale - "gen" viene
   compilata solo per chi non ha ancora la cittadinanza italiana. */

/* ...e le altre variabili della sezione A che sono davvero utili:
   dove sono nati i genitori (1=In Italia, 2=In altro Paese), il
   loro titolo di studio (1=Nessuno ... 5=Laurea, 6=Non so), e il
   confronto economico con i compagni (1=Più agiata ... 4=Non so) */
title "Sezione A - Paese di nascita e titolo di studio dei genitori, confronto economico con i compagni";
proc freq data=in.integ2gen;
    tables a7 a8 a9 a10 a12 / missing;
run;
title;
/* RISULTATO: circa metà dei padri (49,5%) e delle madri (47,3%) è
   nata in Italia; il titolo di studio più frequente per entrambi i
   genitori è il diploma superiore (40,2% padri, 41,4% madri), seguito
   dalla licenza media; il 54,1% dei ragazzi si percepisce
   "ugualmente agiato" rispetto ai compagni di scuola. */

/* 2.5 - Sezione B "Gli studi": frequenta la scuola (1=Si, 2=No),
   lavora o fa altro (1=Lavoro...5=Altro), ripetenze (1=No mai,
   2=Una volta, 3=Più volte), intenzione di continuare gli studi
   (1=Si, 2=No). "b5","b9","b10" sono importate come testo */
title "Sezione B - Frequenza scolastica, occupazione, ripetenze, intenzione di continuare gli studi";
proc freq data=in.integ2gen;
    tables b1 b5 b9 b10 / missing;
run;
title;
/* RISULTATO: il 95,1% del campione va ancora a scuola (b1=1), per
   questo "b5" (lavora o fa altro) ha il 95,1% di missing: è una
   domanda filtrata, posta solo a chi NON va più a scuola. Tra chi
   ha frequentato la scuola in Italia, l'81,2% non ha mai ripetuto
   un anno (b9=1),il 10,1% l'ha ripetuto. "b10" ha il 56,8% di
   missing perché è posta solo a chi è già a un livello scolastico
   da cui ha senso chiedere se continuerà gli studi. */

/* 2.6 - Sezione C "Cittadinanza e identità": ha la cittadinanza
   italiana (1=Si, 2=No), opinione sulla cittadinanza per nascita
   (1=Subito alla nascita ... 5=No regole stranieri), vorrebbe
   diventare italiano/a (1=Si, 2=No, 3=Non so), quanto si sente
   italiano/a (scala 1-7). "c7", "c14" e "c15" sono importate come
   testo */
title "Sezione C - Cittadinanza italiana, opinione sui criteri di acquisizione per nascita, desiderio di diventare italiano/a, quanto si sente italiano/a";
proc freq data=in.integ2gen;
    tables c3 c14 c15 c7 / missing;
run;
title;
/* RISULTATO: il 58% ha già la cittadinanza italiana (c3=1), in linea
   con quanto visto per "cittad". "c14" ha il 44,5% di missing,
   coerente con il filtro per età (posta solo a chi ha 14-19 anni);
   tra chi risponde, il 30,7% pensa che la cittadinanza debba essere
   riconosciuta subito alla nascita. "c15" ha il 58% di missing,
   esattamente la quota di chi ha già la cittadinanza italiana
   ; tra chi non l'ha ancora, il 24% vorrebbe diventare italiano/a. 
   "c7" ha il 42% di missing: incrociandolo
   con "cittad" si vede che corrisponde esattamente a chi NON ha
   ancora la cittadinanza italiana (cittad=2) — quindi questa domanda
   è posta solo a chi è già cittadino italiano. Tra chi risponde, il
   22% si sente "completamente italiano/a" (c7=7, il valore massimo
   della scala), e in generale i valori alti (5-7) coprono il 43,4%
   delle risposte: un senso di appartenenza nazionale piuttosto forte
   tra chi ha già la cittadinanza. */



/* 2.7 - Sezione D "Le tue relazioni": soddisfazione per amici,
   famiglia e vita in generale, scala 1 (per niente) - 6 (moltissimo) */
title "Sezione D - Soddisfazione per amici, famiglia, vita in generale (scala 1-6)";
proc freq data=in.integ2gen;
    tables d15 d16 d17 / missing;
run;
title;
/* RISULTATO: la soddisfazione è alta su tutti i tre fronti, con la
   maggioranza concentrata sui valori 4-6: il 40,2% è "molto"
   soddisfatto delle relazioni con gli amici, il 35,6%+34,9%
   (=70,5%) lo è "molto" o "moltissimo" per la famiglia, e il 36,3%
   "molto" per la vita che fa. Pochissimi rispondenti scelgono i
   valori bassi 1-2 (sotto il 4% in tutti i casi). */

/* Episodi di bullismo/cyberbullismo subiti negli ultimi 12 mesi,
   scala 1 (no, mai) - 5 (tutti i giorni) */
title "Sezione D - Episodi di bullismo e cyberbullismo subiti negli ultimi 12 mesi (scala 1-5)";
proc freq data=in.integ2gen;
    tables d18 d19 d20 d21 d22 / missing;
run;
title;
/* RISULTATO: la forma di vittimizzazione più diffusa è essere
   insultati di persona (d19): solo il 49,4% dichiara di non averlo
   mai subito, contro l'88,2% per le aggressioni fisiche (d20, la
   meno diffusa). Gli insulti online (d18) e l'esclusione dai gruppi
   social (d22) riguardano una minoranza ("mai" rispettivamente nel
   74,8% e nell'81,1% dei casi). In generale gli episodi gravi/
   frequenti (valori 4-5) restano sempre sotto il 5-6%. */

/* ...e le altre variabili della sezione D davvero utili: tipo di
   amicizie (1=Soprattutto italiani, 2=Soprattutto stranieri,
   3=Entrambi), partecipazione a feste/eventi (1=Si, 2=No), uso dei
   social (1/2=Si su uno o più social, 3=No), nuove amicizie online
   (1=Si, 2=No), si è mai innamorato/a (1=Si, 2=No, 3=Non rispondo),
   ha un/a fidanzato/a (1=Si, 2=No non lo vorrebbe, 3=No ma gli/le
   piacerebbe), ha un/a confidente (1=Si uno/a, 2=Si più di uno/a,
   3=No). */
title "Sezione D - Tipo di amicizie, social network, vita affettiva, confidenza con amici";
proc freq data=in.integ2gen;
    tables d2 d3 d8 d9 d10 d11 d14 / missing;
run;
title;
/* RISULTATO: quasi metà del campione (49,9%) ha amicizie
   "soprattutto italiane", il 42,4% ha amicizie sia italiane che
   straniere, solo il 4,7% ha amicizie soprattutto straniere. L'88%
   ha partecipato a feste/eventi organizzati nell'ultimo anno. Il
   55,9% ha un profilo su più  social network. "d10" e "d11"
   hanno entrambe il 44,5% di missing, coerente con il filtro per
   età (poste solo a chi ha 14-19 anni); tra chi risponde, il 33,1%
   si è già innamorato/a almeno una volta. Il 46,8% ha più di un
   amico/a confidente. */



/* 2.8 - Sezione E "Tempo libero": legge libri (1=Si, 2=No), fa
   sport (1=Si, 2=No), ha fatto vacanze (1=Si solo Italia,2=Si solo all'Estero,3=Si entrambi)*/
title "Sezione E - Lettura, sport, vacanze nel tempo libero";
proc freq data=in.integ2gen;
    tables e3 e6 e9 / missing;
run;
title;
/* RISULTATO: il campione è abbastanza equilibrato su lettura (53,3%
   legge libri nel tempo libero) e sport (59,8% ne pratica); per le
   vacanze la modalità più frequente è "solo in Italia" (37,9%),
   seguita da "sia in Italia che all'Estero"(29,5%) mentre 
   il 18,5% non ha fatto nessuna vacanza negli ultimi 12 mesi.*/

/* Sezione F "Progetti futuri": visione del futuro (1=Mi affascina,
   2=Mi fa paura, 3=Non ci penso,9=non so), immagina di vivere in coppia da
   grande (1=Si...4=Non so), pensa di sposarsi (1=Si, 2=No, 3=Non ci
   ho pensato), vorrebbe avere figli (1=Si...4=Ha già figli).
   "f5" è importata come testo */
title "Sezione F - Visione del futuro, vita di coppia, matrimonio, figli";
proc freq data=in.integ2gen;
    tables f1 f4 f5 f7 / missing;
run;
title;
/* RISULTATO: il futuro affascina più di quanto spaventi (42,9% vs
   27,6%). Il 69,7% immagina di vivere in coppia da grande. "f5" ha
   il 30,3% di missing perché posta solo a chi ha risposto "Si"a f4;
   tra chi risponde, il 52,1% pensa di sposarsi. 
   Il 65,7% vorrebbe avere figli da grande. */


   










































/***********************
  FASE 3 - PREPARAZIONE DEI DATI
  Obiettivo: creare un sottoinsieme con le variabili di interesse,
  correggere i tipi di variabile, pulire i valori mancanti/anomali,
  etichettare le variabili, definire formati descrittivi e
  costruire alcuni indicatori compositi utili per la fase di analisi.

**********************/


/* 3.1 - Creo un subset con solo le variabili utili al progetto, e
   correggo subito i tipi di variabile: nella Fase 2 abbiamo scoperto
   che gen, b9, c7, c14, c15, d2, d10, d11, f5 sono state importate
   come testo invece che come numero (per via di celle con uno
   spazio vuoto nel file excel, dovute ai salti del questionario,
   vedi punto 3.2). Le rinomino con il suffisso _c, poi le ricreo
   come numeriche con input().*/
  
data _step1;
    set in.integ2gen (keep= progr sesso citt7 reg rip cittad cleta
                             a8 a10 a11 a12
                             b1
                             c3
                             d14
                             d15 d16 d17 d18 d19 d20 d21 d22
                             e6
                             coeffin
                             gen b9 c7 c14 c15 d2 d10 d11 f5
                       rename=(gen=gen_c b9=b9_c c7=c7_c c14=c14_c
                                c15=c15_c d2=d2_c d10=d10_c d11=d11_c
                                f5=f5_c));

    gen  = input(gen_c, best12.);
    b9   = input(b9_c, best12.);
    c7   = input(c7_c, best12.);
    c14  = input(c14_c, best12.);
    c15  = input(c15_c, best12.);
    d2   = input(d2_c, best12.);
    d10  = input(d10_c, best12.);
    d11  = input(d11_c, best12.);
    f5   = input(f5_c, best12.);

    drop gen_c b9_c c7_c c14_c c15_c d2_c d10_c d11_c f5_c;
run;


/* Controllo semplice: il numero di osservazioni di _step1 deve
   essere uguale a quello di in.integ2gen ( 39.214).*/
title "Controllo numero di osservazioni dopo la correzione dei tipi";
proc contents data=_step1;
run;
title;

/* Controllo valori anomali su TUTTE le variabili-scala usate nel
   progetto, fatto qui apposta: solo adesso, dopo aver corretto i
   tipi nel passo precedente, sono tutte numeriche insieme (prima,
   in Fase 2, alcune erano ancora testo e non si potevano
   controllare con proc univariate). Se compare un valore fuori dal
   range previsto (es. un 7 dove la scala arriva a 5) significa che
   c'è un codice di "non risponde/non sa" da trattare come mancante
   nella pulizia del prossimo passo (3.2) */
title "Controllo valori anomali su tutte le variabili-scala (prima della pulizia)";
proc univariate data=_step1;
    var a11 a8 a10 a12 b9 c7 c14 c15 d2 d10 d11 f5
        d15 d16 d17 d18 d19 d20 d21 d22;
run;
title;
/* RISULTATO: tutte le variabili rispettano il range previsto dal
   questionario (es. min=1 max=4 per a11/a12, min=1 max=6 per
   a8/a10, min=1 max=7 per c7, min=1 max=5 per c14, min=1 max=3 per
   b9/c15/d2/d10/d11/f5, min=1 max=6 per d15-d17, min=1 max=5 per
   d18-d22): non emergono valori anomali da correggere oltre ai
   missing strutturali già documentati. */

/* 3.2 - Pulizia dei valori mancanti/anomali.
   ATTENZIONE: il questionario INTEG2GEN ha molte domande "filtrate",
   cioè poste solo a chi rispetta una certa condizione (vedi
   questionario ufficiale). I missing che ne derivano NON sono errori
   o "non risposte", ma missing strutturali dovuti al percorso del
   questionario. I casi più importanti per le variabili che uso sono:
   - B9 (ripetenze scolastiche): posta solo a chi nel percorso scuola
     arriva alla domanda B8/B9 (non a chi non va a scuola o va
     all'università, che saltano direttamente più avanti)
   - D10 e D11 (vita sentimentale): poste solo a chi ha 14-19 anni
     (cleta=2)
   - C14 (giudizio su cittadinanza per nascita): posta solo a chi ha
     14-19 anni (cleta=2)
   - C15 (vorrebbe diventare italiano/a): posta solo se C3=2
     (cioè a chi NON ha già la cittadinanza italiana)
   
   Per queste variabili, quindi, NON tratto il missing come un
   "valore anomalo da correggere": è normale e previsto. Mi limito a
   riportare a missing (.) solo i valori realmente fuori dal range
   di risposta valido (es. un valore 7 dove sono ammessi solo 1-5),
   che invece può segnalare un vero errore di codifica o un
   "non so/non risponde" mascherato.*/
data _step2;
    set _step1;

    /* ha già la cittadinanza italiana: 1=Si, 2=No (è il filtro di C15) */
    if c3 not in (1,2) then c3 = .;

    /* genere: 1=Maschio, 2=Femmina */
    if sesso not in (1,2) then sesso = .;

    /* cittadinanza italiana/straniera: 1=Italiano, 2=Straniero */
    if cittad not in (1,2) then cittad = .;

    /* generazione migratoria: 0=nato in Italia, 1-3=arrivato in Italia
       a età diverse */
    if gen not in (0,1,2,3) then gen = .;

    /* classe di età: 1=11-13 anni, 2=14-19 anni */
    if cleta not in (1,2) then cleta = .;

    /* ripartizione geografica: 1=Nord-Ovest, 2=Nord-Est, 3=Centro,
       4=Sud e Isole */
    if rip not in (1,2,3,4) then rip = .;

   
    /* condizione economica familiare: scala 1-4 */
    if a11 not in (1,2,3,4) then a11 = .;

    /* titolo di studio dei genitori: scala 1-6 (6=non so, lo tratto
       come categoria informativa e non come missing) */
    if a8  not in (1,2,3,4,5,6) then a8  = .;
    if a10 not in (1,2,3,4,5,6) then a10 = .;

    /* confronto economico con i compagni: scala 1-4 */
    if a12 not in (1,2,3,4) then a12 = .;

    /* ripetenze scolastiche: scala 1-3 */
    if b9 not in (1,2,3) then b9 = .;

    /* tipo di amicizie (italiani/stranieri/entrambi): scala 1-3 */
    if d2 not in (1,2,3) then d2 = .;

    /* si è mai innamorato/a (filtro di D11/D12...): 1=Si 2=No 3=Non rispondo */
    if d10 not in (1,2,3) then d10 = .;

    /* ha attualmente un fidanzato/a: scala 1-3 */
    if d11 not in (1,2,3) then d11 = .;

    /* pensa di sposarsi: scala 1-3 */
    if f5 not in (1,2,3) then f5 = .;

    /* quanto si sente italiano/a: scala 1-7 */
    if c7 not in (1,2,3,4,5,6,7) then c7 = .;

    /* opinione su cittadinanza per nascita: scala 1-5 */
    if c14 not in (1,2,3,4,5) then c14 = .;

    /* vorrebbe diventare italiano/a: 1=Si 2=No 3=Non so */
    if c15 not in (1,2,3) then c15 = .;

    /* soddisfazione amici/famiglia/vita: scala 1-6 */
    if d15 not in (1,2,3,4,5,6) then d15 = .;
    if d16 not in (1,2,3,4,5,6) then d16 = .;
    if d17 not in (1,2,3,4,5,6) then d17 = .;

    /* episodi di bullismo/cyberbullismo: scala 1-5 (1=mai, 5=tutti i giorni) */
    if d18 not in (1,2,3,4,5) then d18 = .;
    if d19 not in (1,2,3,4,5) then d19 = .;
    if d20 not in (1,2,3,4,5) then d20 = .;
    if d21 not in (1,2,3,4,5) then d21 = .;
    if d22 not in (1,2,3,4,5) then d22 = .;

    /* frequenta la scuola: 1=Si, 2=No */
    if b1 not in (1,2) then b1 = .;

    /* ha un amico/a confidente: 1=Si uno/a, 2=Si più di uno/a, 3=No */
    if d14 not in (1,2,3) then d14 = .;

    /* fa sport nel tempo libero: 1=Si, 2=No */
    if e6 not in (1,2) then e6 = .;
run;
/* 3.3 - Verifica della pulizia sulle variabili anagrafiche/geografiche:
   il numero di missing dopo la pulizia deve essere coerente con quanto
   osservato nella Fase 2 */
proc freq data=_step2;
    tables sesso cittad gen cleta rip / missing;
run;

/* 3.3bis - Verifica che il missing delle domande filtrate sia
   davvero "strutturale" e non casuale: ad esempio C15 dovrebbe
   essere missing per (quasi) tutti quelli che hanno già la
   cittadinanza italiana (c3=1), e C14/D11 dovrebbero essere missing
   per chi ha 11-13 anni (cleta=1) */
proc freq data=_step2;
    tables c3*c15 / missing nopercent;
run;

proc freq data=_step2;
    tables cleta*c14 cleta*d11 / missing nopercent;
run;


/* 3.4 - Definizione di formati descrittivi per rendere più leggibili
   le tabelle di frequenza .
   IMPORTANTE: li salvo nella libreria PERMANENTE Library (non in work,
   che è temporanea e si svuota quando si chiude SAS).*/
libname library '/home/u64488946/progetto_esplorazione';
proc format library=Library;
    value sesso_fmt 1='Maschio' 2='Femmina';
    value cittad_fmt 1='Italiano' 2='Straniero';
    value gen_fmt 0='Nato in Italia' 1='Arrivato <6 anni'
                  2='Arrivato 6-10 anni' 3='Arrivato a 11+ anni';
    value cleta_fmt 1='11-13 anni' 2='14-19 anni';
    value rip_fmt 1='Nord-Ovest' 2='Nord-Est' 3='Centro' 4='Sud e Isole';
    value a11_fmt 1='Per niente buona' 2='Non molto buona'
                  3='Sufficientemente buona' 4='Molto buona';
    
    value edu_fmt 1='Nessuno' 2='Licenza elementare' 3='Licenza media'
                  4='Diploma superiore' 5='Laurea o Dottorato' 6='Non so';
    value a12_fmt 1='Più agiata' 2='Ugualmente agiata'
                  3='Meno agiata' 4='Non so';
    value b9_fmt  1='No, mai' 2='Si, una volta' 3='Si, più volte';
    value d2_fmt  1='Soprattutto italiani' 2='Soprattutto stranieri'
                  3='Sia italiani sia stranieri';
    value d11_fmt 1='Si' 2='No, non lo vorrei' 3='No, ma mi piacerebbe';
    value bull_fmt 1='No, mai' 2='Qualche volta' 3='Più volte al mese'
                   4='Più volte a settimana' 5='Tutti i giorni';
    value f5_fmt  1='Si' 2='No' 3='Non ci ho pensato/non so';
    value sino_fmt  1='Si' 2='No';
    value d14_fmt 1='Si, uno/a' 2='Si, più di uno/a' 3='No';
run;

/* Dico a SAS di cercare i formati anche nella libreria permanente,
	così trova sesso_fmt., gen_fmt., ecc. da ora
   	in avanti in questa sessione e in tutte le sessioni successive */
options fmtsearch=(library);

/* Applico i formati ed etichette descrittive */
data in.interset;
    set _step2;
    format sesso sesso_fmt.
           cittad cittad_fmt.
           gen gen_fmt.
           cleta cleta_fmt.
           rip rip_fmt.
           a11 a11_fmt.
           a8 a10 edu_fmt.
           a12 a12_fmt.
           b9 b9_fmt.
           d2 d2_fmt.
           d11 d11_fmt.
           f5 f5_fmt.
           d18 d19 d20 d21 d22 bull_fmt.
           b1 e6 sino_fmt.
           d14 d14_fmt.;

    label sesso  = "Genere"
          cittad = "Cittadinanza"
          gen    = "Generazione migratoria"
          cleta  = "Classe di età"
          rip    = "Ripartizione geografica"
          a11    = "Condizione economica familiare"
          a8     = "Titolo di studio del padre"
          a10    = "Titolo di studio della madre"
          a12    = "Confronto economico con i compagni"
          b9     = "Ripetenze scolastiche"
          d2     = "Tipo di amicizie (italiani/stranieri)"
          d11    = "Ha attualmente un fidanzato/a"
          f5     = "Pensa di sposarsi"
          c7     = "Quanto si sente italiano/a (1-7)"
          d15    = "Soddisfazione relazioni con gli amici"
          d16    = "Soddisfazione relazioni con la famiglia"
          d17    = "Soddisfazione per la vita che fa"
          d18    = "Insultato/a online (ultimi 12 mesi)"
          d19    = "Insultato/a di persona (ultimi 12 mesi)"
          d20    = "Minacciato/a o aggredito/a fisicamente"
          d21    = "Escluso/a da uscite/eventi di gruppo"
          d22    = "Escluso/a da chat/gruppi online"
          b1     = "Frequenta la scuola"
          d14    = "Ha un amico/a confidente"
          e6     = "Fa sport nel tempo libero";
run;

/* Controllo finale: numero di osservazioni del dataset permanente
   in.interset, pronto per la Fase 4 */
title "Controllo finale: struttura del dataset permanente in.interset";
proc contents data=in.interset;
run;
title;

proc print data=in.interset(obs=10) label;
run;
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   


/***********************
  FASE 4 - ANALISI DEI DATI
  Obiettivo: descrivere il campione e individuare le relazioni
  più significative tra le caratteristiche socio-demografiche,
  le esperienze di bullismo e la soddisfazione di vita.
**********************/



/* I formati (sesso_fmt, gen_fmt, ecc.) sono stati salvati in Fase 3
   nella libreria permanente "library". Questa riga dice a SAS di andarli
   a cercare anche lì (di default cerca solo in work), così le
   tabelle di questa fase mostrano le etichette e non i codici
   numerici grezzi */
options fmtsearch=(library);

/* 4.0 - Test di coerenza interna (Alpha di Cronbach) sulle domande
   grezze, PRIMA di costruire gli indicatori compositi: serve a
   verificare se ha senso unire più domande in un unico indice
   (media), cioè se "misurano" davvero la stessa cosa nella stessa
   persona. Un valore di alpha > 0.70 indica una buona coerenza
   interna */
title "Alpha di Cronbach - indice di bullismo (D18-D22)";
proc corr data=in.interset alpha nocorr;
    var d18 d19 d20 d21 d22;
run;
title;
/* RISULTATO: Alpha di Cronbach pari a circa 0,70, al limite della
   soglia di buona coerenza interna: le 5 forme di vittimizzazione
   tendono a manifestarsi insieme nelle stesse persone, quindi è
   giustificato sintetizzarle in un unico indice di bullismo */

title "Alpha di Cronbach - indice di soddisfazione di vita (D15-D17)";
proc corr data=in.interset alpha nocorr;
    var d15 d16 d17;
run;
title;
/* RISULTATO: Alpha di Cronbach pari a circa 0,71, sopra la soglia
   di buona coerenza interna: la soddisfazione per amici, famiglia e
   vita in generale sono abbastanza coerenti tra loro nella stessa
   persona, quindi è giustificato sintetizzarle in un unico indice
   di soddisfazione di vita */

/* 4.0bis - Creazione degli indicatori compositi, ora che l'Alpha di
   Cronbach (punto 4.0) ha confermato che ha senso costruirli. Le
   medie vengono calcolate solo se non manca nessuna componente, in
   modo da non distorcere l'indicatore con dati parziali.
   ATTENZIONE: scrivo il risultato in un dataset di lavoro
   "analisi" (in WORK, temporaneo), non direttamente in in.interset.*/

data analisi;
    set in.interset;

    /* indice di bullismo/vittimizzazione (online + di persona):
       valori più alti = più episodi subiti */
    if n(d18,d19,d20,d21,d22) = 5 then
        bullismo_indx = mean(d18,d19,d20,d21,d22);

    /* indice di soddisfazione di vita (amici, famiglia, vita in generale) */
    if n(d15,d16,d17) = 3 then
        satisf_indx = mean(d15,d16,d17);

    label bullismo_indx = "Indice di vittimizzazione/bullismo (1-5)"
          satisf_indx   = "Indice di soddisfazione di vita (1-6)";
run;

title "Controllo: statistiche descrittive degli indicatori appena creati";
proc means data=analisi n mean std min max;
    var bullismo_indx satisf_indx;
run;
title;
/* RISULTATO: bullismo_indx ha n=39.214 (nessun missing), media 1,39,
   range 1-5: il campione riporta in media un livello di
   vittimizzazione basso. satisf_indx ha n=39.214, media 4,69, range
   1-6: il campione riporta in media una soddisfazione di vita alta. */

/* 4.1 - Descrizione del campione: genere, cittadinanza, generazione
   migratoria, classe di età, ripartizione geografica */
title "Composizione del campione: genere, cittadinanza, generazione migratoria, età, area geografica";
proc freq data=analisi;
    tables sesso cittad gen cleta rip;
run;
title;
/* RISULTATO: campione equilibrato per genere (51,6% maschi, 48,4%
   femmine); il 58% ha già la cittadinanza italiana; il 44,5% ha
   11-13 anni e il 55,5% ha 14-19 anni; più concentrato al Sud e
   Isole (31,5%) rispetto al Nord-Ovest (20,1%). */

/* 4.2 - Condizione economica familiare per cittadinanza:
   utile per vedere se le famiglie straniere percepiscono una
   condizione economica diversa rispetto a quelle italiane */
title "Condizione economica familiare percepita, per cittadinanza";
proc freq data=analisi;
    tables cittad*a11 / nocol nopercent;
run;
title;
/* RISULTATO: chi ha già la cittadinanza italiana descrive la
   condizione economica familiare come "molto buona" più spesso
   (18,3%) di chi è ancora straniero (11,9%); chi è ancora straniero
   segnala più spesso una condizione "non molto buona" (18,1% contro
   8,3%): una leggera differenza economica percepita tra i due gruppi. */

/* 4.2bis - Titolo di studio dei genitori e confronto economico con
   i compagni, per cittadinanza: permette di capire se il background
   familiare dei ragazzi stranieri è in media diverso da quello dei
   ragazzi italiani */
title "Titolo di studio dei genitori e confronto economico con i compagni, per cittadinanza";
proc freq data=analisi;
    tables cittad*a8 cittad*a10 cittad*a12 / nocol nopercent;
run;
title;
/* RISULTATO: i genitori di chi ha già la cittadinanza italiana
   hanno titoli di studio più alti (45,8% diploma e 19,6% laurea per
   i padri) rispetto ai genitori di chi è ancora straniero (32,6%
   diploma e 8,1% laurea); chi ha già la cittadinanza italiana si
   sente più spesso "ugualmente agiato" rispetto ai compagni (60,2%
   contro 45,6%), mentre chi è straniero si sente più spesso "meno
   agiato" (25,3% contro 14%). */

/* 4.2ter - Tipo di amicizie (italiani/stranieri/entrambi) per
   generazione migratoria: ci aspettiamo che chi è nato in Italia
   abbia più amicizie "soprattutto italiane" rispetto a chi è
   arrivato più di recente */
title "Tipo di amicizie per generazione migratoria";
proc freq data=analisi;
    tables gen*d2 / nocol nopercent;
run;
title;
/* RISULTATO: chi è arrivato in Italia dopo gli 11 anni (gen=3) ha
   meno spesso amicizie "soprattutto italiane" (23,7%) rispetto a
   chi è nato in Italia (gen=0, 31,8%), e più spesso amicizie
   "soprattutto straniere" (15,1% contro 9,6%): un segnale che
   l'integrazione amicale è più lenta per chi arriva più tardi. */

/* 4.3 - Statistiche descrittive degli indicatori per genere:
   media, deviazione standard, minimo e massimo */
title "Indicatori compositi (bullismo, soddisfazione) per genere";
proc means data=analisi n mean std min max;
    class sesso;
    var bullismo_indx satisf_indx;
run;
title;
/* RISULTATO: il bullismo subito è molto simile tra maschi (media
   1,40) e femmine (1,38); le femmine riportano una soddisfazione di
   vita leggermente più bassa (4,59 contro 4,79 dei maschi). */

/* 4.4 - Stesse statistiche per generazione migratoria: permette di
   capire se chi è nato in Italia ha esperienze diverse rispetto a
   chi è arrivato da più o meno tempo */
title "Indicatori compositi (bullismo, soddisfazione) per generazione migratoria";
proc means data=analisi n mean std min max;
    class gen;
    var bullismo_indx satisf_indx;
run;
title;
/* RISULTATO: il bullismo subito è praticamente costante tra le
   diverse generazioni migratorie (da 1,37 a 1,43); la soddisfazione
   di vita invece scende leggermente per chi è arrivato in Italia
   più tardi (4,41 per chi è arrivato dopo gli 11 anni, contro 4,60
   per chi è nato in Italia): un piccolo segnale che l'arrivo più
   tardivo è associato a una soddisfazione di vita un po' più bassa. */

/* 4.5 - Analisi di correlazione: relazione tra l'indice di bullismo
   subito e la soddisfazione di vita. Una correlazione negativa tra
   bullismo e soddisfazione confermerebbe l'aspettativa che subire
   episodi di bullismo è associato a una minore soddisfazione di vita */
title "Correlazione tra bullismo subito e soddisfazione di vita";
proc corr data=analisi;
    var bullismo_indx satisf_indx;
run;
title;
/* RISULTATO: il bullismo subito correla negativamente con la
   soddisfazione di vita (r=-0,31): più episodi di vittimizzazione,
   minore soddisfazione di vita. */

/* 4.6 - Tabella di contingenza tra genere e aver subito episodi di
   bullismo "di persona" (d19), per vedere se ci sono differenze tra
   maschi e femmine */
title "Episodi di bullismo subiti di persona, per genere";
proc freq data=analisi;
    tables sesso*d19 / nocol nopercent;
run;
title;
/* RISULTATO: la distribuzione è molto simile tra maschi e femmine
   (circa il 49-50% in entrambi i casi non ha mai subito insulti di
   persona); i maschi riportano una quota leggermente più alta di
   episodi frequenti (valori 4-5: 5,9% contro 4,2% delle femmine),
   ma la differenza tra i generi resta complessivamente piccola. */

/* 4.7 - Soddisfazione di vita media in base al tipo di amicizie
   (d2): un'integrazione sociale più ampia (amicizie sia italiane
   che straniere) potrebbe essere associata a una maggiore
   soddisfazione */
title "Soddisfazione di vita media, per tipo di amicizie";
proc means data=analisi n mean std;
    class d2;
    var satisf_indx;
run;
title;
/* RISULTATO: chi ha amicizie "soprattutto italiane" riporta la
   soddisfazione di vita più alta (4,78), seguito da chi ha
   amicizie mix italiane/straniere (4,69); chi ha amicizie
   "soprattutto straniere" riporta invece la soddisfazione più bassa
   (4,30): un segnale che reti amicali più centrate sul gruppo
   maggioritario (o comunque diversificate) sono associate a un
   maggiore benessere percepito. */

/* 4.8 - Frequenza scolastica per cittadinanza: ci aspettiamo una
   quota leggermente più alta di abbandono scolastico tra chi è
   ancora straniero */
title "Frequenza scolastica, per cittadinanza";
proc freq data=analisi;
    tables cittad*b1 / nocol nopercent;
run;
title;
/* RISULTATO: la quasi totalità del campione frequenta ancora la
   scuola in entrambi i gruppi, ma chi è straniero ha una quota
   leggermente più alta di chi non la frequenta più (6% contro 4,1%
   degli italiani): una piccola differenza, ma nella direzione
   attesa di un rischio di abbandono scolastico leggermente
   maggiore tra gli stranieri. */

/* 4.9 - Sport nel tempo libero per genere, e relazione con la
   soddisfazione di vita: lo sport è spesso associato a benessere */
title "Sport nel tempo libero, per genere";
proc freq data=analisi;
    tables sesso*e6 / nocol nopercent;
run;
title;
/* RISULTATO: i maschi fanno sport più spesso delle femmine (69,9%
   contro 49,2%): una differenza di genere piuttosto marcata. */

title "Soddisfazione di vita media, per chi fa sport o no";
proc means data=analisi n mean std;
    class e6;
    var satisf_indx;
run;
title;
/* RISULTATO: chi fa sport riporta una soddisfazione di vita più
   alta (4,84) di chi non ne fa (4,48): coerente con la letteratura
   che associa l'attività fisica al benessere psicologico. */

/* 4.10 - Avere un amico/a confidente e soddisfazione di vita */
title "Soddisfazione di vita media, per presenza di un amico/a confidente";
proc means data=analisi n mean std;
    class d14;
    var satisf_indx;
run;
title;
/* RISULTATO: chi ha più di un confidente riporta la soddisfazione
   più alta (4,86), seguito da chi ne ha uno solo (4,65); chi non ha
   nessun confidente riporta la soddisfazione più bassa (4,32): le
   relazioni di fiducia sembrano un fattore protettivo importante
   per il benessere percepito. */

/*
   SINTESI GENERALE DEI RISULTATI DELLA FASE 4:
   - Entrambi gli indicatori compositi (bullismo_indx, satisf_indx)
     hanno una coerenza interna accettabile (alpha~0,70 e ~0,71),
     quindi è giustificato usarli come indici unici nelle analisi.
   - Il bullismo subito è abbastanza diffuso ma di intensità
     contenuta, simile tra generi e generazioni migratorie, ed è
     associato a una soddisfazione di vita più bassa.
   - Chi arriva in Italia più tardi (gen=3) mostra una soddisfazione
     di vita leggermente più bassa e meno amicizie "italiane".
   - Le famiglie di chi ha già la cittadinanza italiana riportano in
     media un background socio-economico leggermente migliore, e un
     rischio di abbandono scolastico un po' più basso.
   - Le femmine fanno meno sport dei maschi, ma riportano una
     soddisfazione di vita comunque vicina a quella dei maschi.
   - Fare sport e avere un amico/a confidente sono associati a una
     soddisfazione di vita più alta: due possibili fattori
     protettivi del benessere su cui si potrebbe intervenire.
*/






























/*FASE 5 - REPORTISTICA
  Obiettivo: rappresentare graficamente i risultati più interessanti
  ottenuti nella fase di analisi, per renderli leggibili in una
  presentazione finale.*/




/* 5.1 - Composizione del campione per genere e cittadinanza */
proc sgplot data=analisi;
    vbar sesso / group=cittad groupdisplay=cluster;
    title "Distribuzione del campione per genere e cittadinanza";
run;
title;

/* 5.2 - Distribuzione per generazione migratoria */
proc sgplot data=analisi;
    vbar gen;
    title "Distribuzione del campione per generazione migratoria";
run;
title;

/* 5.3 - Distribuzione per ripartizione geografica */
proc sgplot data=analisi;
    vbar rip;
    title "Distribuzione del campione per ripartizione geografica";
run;
title;

/* 5.4 - Condizione economica familiare percepita, confrontata
   per cittadinanza (italiani vs stranieri) */
proc sgplot data=analisi;
    vbar a11 / group=cittad groupdisplay=cluster;
    title "Condizione economica familiare percepita per cittadinanza";
run;
title;

/* 5.4bis - Soddisfazione di vita media per tipo di amicizie
   (soprattutto italiane, soprattutto straniere, mix) */
proc sgplot data=analisi;
    vbar d2 / response=satisf_indx stat=mean;
    title "Soddisfazione di vita media per tipo di amicizie";
run;
title;

/* 5.5 - Boxplot dell'indice di soddisfazione di vita per genere */
proc sgplot data=analisi;
    vbox satisf_indx / category=sesso;
    title "Soddisfazione di vita per genere";
run;
title;

/* 5.6 - Boxplot dell'indice di bullismo subito per generazione
   migratoria: utile per vedere se chi è arrivato più di recente
   subisce più episodi rispetto a chi è nato in Italia */
proc sgplot data=analisi;
    vbox bullismo_indx / category=gen;
    title "Indice di bullismo subito per generazione migratoria";
run;
title;

/* 5.7 - Scatter plot tra bullismo subito e soddisfazione di vita */
proc sgplot data=analisi;
    scatter x=bullismo_indx y=satisf_indx;
    reg x=bullismo_indx y=satisf_indx;
    title "Relazione tra bullismo subito e soddisfazione di vita";
run;
title;

/* 5.8 - Heatmap: livello medio di soddisfazione di vita per
   ripartizione geografica e genere, per avere un riepilogo sintetico */
proc means data=analisi noprint nway;
    class rip sesso;
    var satisf_indx;
    output out=satisf_summary mean=satisf_media;
run;

proc sgplot data=satisf_summary;
    heatmap x=rip y=sesso / colorresponse=satisf_media colormodel=(yellow orange red);
    text x=rip y=sesso text=satisf_media;
    title "Soddisfazione di vita media per ripartizione geografica e genere";
run;
title;

/* 5.9 - Sport nel tempo libero per genere, e relazione con la
   soddisfazione di vita (vedi Fase 4, punto 4.9) */
proc sgplot data=analisi;
    vbar sesso / group=e6 groupdisplay=cluster;
    title "Chi fa sport nel tempo libero, per genere";
run;
title;

proc sgplot data=analisi;
    vbox satisf_indx / category=e6;
    title "Soddisfazione di vita per chi fa sport o no";
run;
title;

/* 5.10 - Soddisfazione di vita per presenza di un amico/a
   confidente (vedi Fase 4, punto 4.10) */
proc sgplot data=analisi;
    vbox satisf_indx / category=d14;
    title "Soddisfazione di vita per presenza di un amico/a confidente";
run;
title;