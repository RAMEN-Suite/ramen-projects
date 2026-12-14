/* [STEP 000] Detect UUID function */
CALL
  apoc.cypher.run(
    'SHOW USER DEFINED FUNCTIONS EXECUTABLE BY CURRENT USER
   YIELD name
   WHERE name = "atag.deterministicUUID"
   RETURN count(name) AS n',
    {}
  )
  YIELD value

WITH
  CASE
    WHEN value.n > 0 THEN 'RETURN atag.deterministicUUID($uid)'
    ELSE 'RETURN randomUUID()'
  END AS uuidQuery

// [STEP 000] clean the regesta data and import all Regesta nodes
LOAD CSV WITH HEADERS FROM 'https://gitlab.rlp.net/adwmainz/regesta-imperii/lab/regesta-imperii-data/-/raw/main/data/regesta-csv/RI_alles.csv' AS line FIELDTERMINATOR '\t'
WITH line, uuidQuery
// WHERE line.identifier =~ 'RI III,2,3 .*' // Regesten Heinrich IV.
// WHERE line.identifier =~ 'RI IV,4,4,.*' // RI 4 Papstregesten
// WHERE line.identifier =~ 'RI IV,2,.*' // Regesten Barbarossa
// WHERE line.identifier =~ "RI VI,4,.*" OR line.identifier =~ ".*Regg\. Heinrich VII\. n\..*" // Regesten Heinrich 7
// WHERE line.identifier STARTS WITH '[RI VII] ' // Regesten Ludwik der Bayer
// WHERE line.identifier STARTS WITH "[RI XIII]" OR  line.identifier STARTS WITH "Chmel" // Regesten Friedrich 3
CALL (line, uuidQuery) {
  MERGE (r:Collection:Regesta {uid: line.uid})
    ON CREATE SET
      r.uuid = apoc.cypher.runFirstColumnSingle(uuidQuery, {uid: line.uid}),
      r.label =
        coalesce(nullif(trim(line.`title`), ''), '-') +
        ' - ' +
        coalesce(nullif(trim(line.`identifier`), ''), '-') +
        ' ' +
        coalesce(nullif(trim(line.`date_string`), ''), '-') +
        ', ' +
        coalesce(nullif(trim(line.`locality_string`), ''), '-'),
      r.regid = line.persistent_identifier,
      r.origPlaceOfIssue = line.locality_string,
      r.startDate = line.start_date,
      r.endDate = line.end_date,
      r.externalLinks = line.external_links,
      r.archivalHistory = line.archival_history,
      r.exchangeIdentifier = line.exchange_identifier,
      r.urn = line.urn,
      r.pid = line.pid,
      r.sorting = line.sorting,
      r.bandpk = line.bandpk,
      r.laufendenummer = toInteger(line.laufendenummer),
      r.regestennummernorm = line.regestennummernorm,
      r.identifier = line.identifier,
      r.date = line.date_string

  WITH
    r,
    line,
    CASE
      WHEN
        line.`title` IS NOT NULL
        THEN {l: 'title', lbl: ['Title'], t: line.`title`}
    END AS d0,
    CASE
      WHEN
        line.`identifier` IS NOT NULL
        THEN {l: 'identifier', lbl: ['Identifier'], t: line.`identifier`}
    END AS d1,
    CASE
      WHEN
        line.`date_string` IS NOT NULL
        THEN {l: 'date', lbl: ['Date'], t: line.`date_string`}
    END AS d2,
    CASE
      WHEN
        line.`locality_string` IS NOT NULL
        THEN
          {l: 'placeOfIssue', lbl: ['PlaceOfIssue'], t: line.`locality_string`}
    END AS d3,
    CASE
      WHEN
        line.`summary` IS NOT NULL
        THEN {l: 'summary', lbl: ['Summary'], t: line.`summary`}
    END AS d4,
    CASE
      WHEN
        line.`original_date` IS NOT NULL
        THEN {l: 'originalDate', lbl: ['OriginalDate'], t: line.`original_date`}
    END AS d5,
    CASE
      WHEN
        line.`verso_note` IS NOT NULL
        THEN {l: 'chanceryNotation', lbl: ['ChanceryNotation'], t: line.`verso_note`}
    END AS d6,
    CASE
      WHEN
        line.`witnesses` IS NOT NULL
        THEN {l: 'witnesses', lbl: ['Witnesses'], t: line.`witnesses`}
    END AS d7,
    CASE
      WHEN
        line.`incipit` IS NOT NULL
        THEN {l: 'incipit', lbl: ['Incipit'], t: line.`incipit`}
    END AS d8,
    CASE
      WHEN
        line.`clerk` IS NOT NULL
        THEN {l: 'clerk', lbl: ['Clerk'], t: line.`clerk`}
    END AS d9,
    CASE
      WHEN
        line.`recipient` IS NOT NULL
        THEN {l: 'recipient', lbl: ['Recipient'], t: line.`recipient`}
    END AS d10,
    CASE
      WHEN
        line.`chancellor` IS NOT NULL
        THEN {l: 'chancellor', lbl: ['Chancellor'], t: line.`chancellor`}
    END AS d11,
    CASE
      WHEN
        line.`signature` IS NOT NULL
        THEN {l: 'signature', lbl: ['Signature'], t: line.`signature`}
    END AS d12,
    CASE
      WHEN
        line.`signature_addition` IS NOT NULL
        THEN
          {
            l: 'signatureAddition',
            lbl: ['SignatureAddition'],
            t: line.`signature_addition`
          }
    END AS d13,
    CASE
      WHEN
        line.`archival_history` IS NOT NULL
        THEN
          {
            l: 'archivalHistory',
            lbl: ['ArchivalHistory'],
            t: line.`archival_history`
          }
    END AS d14,
    CASE
      WHEN
        line.`literature` IS NOT NULL
        THEN {l: 'literature', lbl: ['Literature'], t: line.`literature`}
    END AS d15,
    CASE
      WHEN
        line.`commentary` IS NOT NULL
        THEN {l: 'commentary', lbl: ['Commentary'], t: line.`commentary`}
    END AS d16,
    CASE
      WHEN
        line.`annotations` IS NOT NULL
        THEN {l: 'annotations', lbl: ['Annotations'], t: line.`annotations`}
    END AS d17,
    CASE
      WHEN
        line.`footnotes` IS NOT NULL
        THEN {l: 'footnotes', lbl: ['Footnotes'], t: line.`footnotes`}
    END AS d18,
    CASE
      WHEN
        line.`externalLinks` IS NOT NULL
        THEN {l: 'externalLinks', lbl: ['ExternalLinks'], t: line.`externalLinks`}
    END AS d19

  WITH
    r,
    [
      x IN
      [
        d0,
        d1,
        d2,
        d3,
        d4,
        d5,
        d6,
        d7,
        d8,
        d9,
        d10,
        d11,
        d12,
        d13,
        d14,
        d15,
        d16,
        d17,
        d18,
        d19
      ]
      WHERE x IS NOT NULL
    ] AS defs

  CALL {
    WITH r, defs
    UNWIND range(0, size(defs) - 1) AS i
    WITH r, defs[i] AS def, i

    CREATE (c:Content:Text {uuid: randomUUID(), label: def.l, origText: def.t})
    CREATE (c)-[:PART_OF]->(r)
    WITH c, def
    SET c: $ (def.lbl)

    // alle div tags löschen
    WITH
    c,
    apoc.text.replace(def.t, '</?div>', '') AS text

    // alle summary tags löschen
    WITH
    c,
    apoc.text.replace(text, '</?summary>', '') AS text

    // alle zusatz tags löschen
    WITH
    c,
    apoc.text.replace(text, '</?zusatz>', '') AS text

    // alle i tags in em tags umwandeln
    WITH
    c,
    apoc.text.replace(text, '<(/?)i>', '<$1em>') AS text

    // alle kursiv tags in em tags umwandeln
    WITH
    c,
    apoc.text.replace(text, '<(/?)kursiv>', '<$1em>') AS text

    // alle name.zeuge tags in span tags umwandeln
    WITH
    c,
    apoc.text.replace(text, '(?s)<name type=\'zeugen\'>(.*?)</name>', '<span class="witnesses">$1</span>') AS text

    // alle name.kanzler tags in span tags umwandeln
    WITH
    c,
    apoc.text.replace(text, '(?s)<name type=\'kanzler\'>(.*?)</name>', '<span class="chancellor">$1</span>') AS text

    // alle print tags in prints tags umwandeln
    WITH
    c,
    apoc.text.replace(text, '(?s)<p class=\'print\'>(.*?)</p>', '<p class=\'prints\'>$1</p>') AS text

    // alle falsch formatierten <spanclass='smallcaps'> tags reparieren
    WITH
    c,
    apoc.text.replace(text, '<spanclass=\'smallcaps\'>', '<span class=\'smallcaps\'>') AS text


    // hochgestellte zeichen umklammern
    WITH
      c,
      apoc.text.replace(text, '<sup>(.*?)</sup>', '<sup>[$1]</sup>') AS text

    // Nach jedem Listenelement einen Zeilenumbruch einfügen
    WITH
      c,
      apoc.text.replace(text, '</li>', '</li>\n') AS text

    // html Kommentare entfernen
    WITH
      c,
      apoc.text.replace(text, '(?s)<!--.*?(-->|$)', '') AS text

    // kaputte span elemente entfernen
    WITH
      c,
      apoc.text.replace(text, '</</span>', '</span>') AS text

    // link tags zu gültigem (custom) html formatierem
    WITH
      c,
      apoc.text.replace(text, '<link\\s+([^>]+)>', '<a href="$1">') AS text

    // format some text that disturbes the html parser
    WITH
      c,
      apoc.text.replace(
        text,
        '(?i)<(?!(?:br|hr|img|input|meta|p|area|base|col|embed|source|track|wbr|em|sup|ol|li|e|nz|a|link|p n=\'ueberlieferung\|span class=\'smallcaps\'|span class=\'smallcaps\')(?=[\\s/>]))(([\\p{L}][\\w:-]*)(?=[\\s/>])[^<>]*)>(?![\\s\\S]*?</\\2\\s*>)',
        '&lt;$1&gt;'
      ) AS text

    // Weg mit den alleine stehenden "<"
    WITH c, apoc.text.replace(text, '<(?![^<>]*>)', '&lt;') AS text

    // Weg mit allen "<" und ">" die wahrscheinlich nur text beinhalten
    WITH
      c,
      apoc.text.replace(text, '<(?!link|a|xref)([^<>]{80,})>', '&lt;') AS text

    SET c.text = text

    RETURN collect(c) AS nodes
  }

  WITH nodes
  UNWIND range(0, size(nodes) - 2) AS j
  WITH nodes[j] AS a, nodes[j + 1] AS b
  CREATE
    (a)-[:HAS_ANNOTATION]->
    (:Annotation:Next {uuid: randomUUID(), label: 'next', type: 'next'})-
      [:REFERS_TO]->
    (b)
} IN TRANSACTIONS OF 100 ROWS;

// clean text properties and create annotations with the neo4j atag plugin
CALL
  apoc.cypher.runManyReadOnly(
    '
    SHOW PROCEDURES YIELD name
    WHERE name = $procedureName
    RETURN count(*) > 0 AS available
  ',
    {procedureName: 'atag.text.import.html'},
    {statistics: false}
  )
  YIELD result

WITH result.available AS available
WHERE available

MATCH (t:Text)
CALL (t) {
  CALL
    apoc.cypher.doIt(
      '
      WITH $t AS t
      WITH
        t,
        CASE
          WHEN t.text IS NOT NULL AND t.htmlText IS NULL THEN t.text
          ELSE null
        END AS newHtmlText

      SET t.htmlText = coalesce(t.htmlText, newHtmlText)
      SET t.text =
        CASE
          WHEN newHtmlText IS NOT NULL THEN null
          ELSE t.text
        END

      WITH t
      CALL atag.text.import.html(
        t,
        "htmlText",
        "Annotation",
        "text",
        "HAS_ANNOTATION"
      )
      YIELD node
//      FOREACH (
//        key IN [k IN keys(node) WHERE k STARTS WITH "attribute:"] |
//      REMOVE node[key]
//      )
      RETURN node
    ',
      {t: t}
    )
    YIELD value
  RETURN value.node AS node
} IN TRANSACTIONS OF 100 ROWS
RETURN count(*) AS resultCount;

MATCH (a:Annotation)
WHERE a.type IS NULL AND a.tag IS NOT NULL
CALL (a) {
  SET a.type = a.tag
} IN TRANSACTIONS OF 1000 ROWS;

MATCH (a:Annotation)
WHERE a.type = a.tag AND a.`attribute:class` IS NOT NULL
CALL (a) {
  SET a.type = a.`attribute:class`
} IN TRANSACTIONS OF 1000 ROWS;

// Regestennummer einzeln erstellen
MATCH (reg:Regesta)
CALL (reg) {
  UNWIND apoc.text.regexGroups(reg.identifier, '.* n\\. (\\S+)$') AS n
  SET reg.regestaNumber = n[1]
} IN TRANSACTIONS OF 1000 ROWS;

// External Links erstellen
MATCH (reg:Regesta)
WHERE reg.externalLinks CONTAINS '<link href='
CALL (reg) {
  UNWIND
    apoc.text.regexGroups(
      reg.externalLinks,
      '<link\\s+href="([^"]+)"[^>]*>(.*?)</link>'
    ) AS link

  MERGE (ref:Annotation {url: link[1], type: "ri:externalLink"})
    ON CREATE SET ref :RegestaAnnotation, ref.url_title = link[2]

  MERGE (reg)-[:HAS_ANNOTATION]->(ref)
} IN TRANSACTIONS OF 1000 ROWS;

MATCH (reg:Regesta)
CALL (reg) {
  REMOVE reg.externalLinks
} IN TRANSACTIONS OF 1000 ROWS;

MATCH (reg:Regesta)
WHERE reg.startDate =~ '^\\d{3}-\\d{2}-\\d{2}$'
SET reg.startDate = '0' + reg.startDate;

MATCH (reg:Regesta)
WHERE reg.endDate =~ '^\\d{3}-\\d{2}-\\d{2}$'
SET reg.endDate = '0' + reg.endDate;

// Falsche Datumsangaben finden
MATCH (reg:Regesta)
WHERE
  reg.startDate IS NOT NULL AND NOT reg.startDate =~ '^\\d{4}-\\d{2}-\\d{2}$'
SET reg.startDateWrong = reg.startDate, reg.startDate = '2021-01-01';

// Falsch formatierte endDate-Werte abfangen
MATCH (reg:Regesta)
WHERE reg.endDate IS NOT NULL AND NOT reg.endDate =~ '^\\d{4}-\\d{2}-\\d{2}$'
SET reg.endDateWrong = reg.endDate, reg.endDate = '2021-01-01';

// Falsche startDate-Werte finden und ersetzen
MATCH (reg:Regesta)
WHERE reg.startDate IS NOT NULL AND reg.startDate =~ '^\\d{4}-\\d{2}-\\d{2}$'

WITH
  reg,
  toInteger(substring(reg.startDate, 0, 4)) AS year,
  toInteger(substring(reg.startDate, 5, 2)) AS month,
  toInteger(substring(reg.startDate, 8, 2)) AS day

WITH
  reg,
  year,
  month,
  day,
  CASE
    WHEN month IN [1, 3, 5, 7, 8, 10, 12] THEN 31
    WHEN month IN [4, 6, 9, 11] THEN 30
    WHEN
      month = 2 AND (year % 400 = 0 OR (year % 4 = 0 AND year % 100 <> 0))
      THEN 29
    WHEN month = 2 THEN 28
    ELSE 0
  END AS maxDay

WHERE month < 1 OR month > 12 OR day < 1 OR day > maxDay

SET reg.startDateWrong = reg.startDate, reg.startDate = '2021-01-01';

MATCH (reg:Regesta)
WHERE reg.endDate IS NOT NULL AND reg.endDate =~ '^\\d{4}-\\d{2}-\\d{2}$'

WITH
  reg,
  toInteger(substring(reg.endDate, 0, 4)) AS year,
  toInteger(substring(reg.endDate, 5, 2)) AS month,
  toInteger(substring(reg.endDate, 8, 2)) AS day

WITH
  reg,
  year,
  month,
  day,
  CASE
    WHEN month IN [1, 3, 5, 7, 8, 10, 12] THEN 31
    WHEN month IN [4, 6, 9, 11] THEN 30
    WHEN
      month = 2 AND (year % 400 = 0 OR (year % 4 = 0 AND year % 100 <> 0))
      THEN 29
    WHEN month = 2 THEN 28
    ELSE 0
  END AS maxDay

WHERE month < 1 OR month > 12 OR day < 1 OR day > maxDay

SET reg.endDateWrong = reg.endDate, reg.endDate = '2021-01-01';

// Datum als Neo4j-Datum ergänzen
// Datum als Neo4j-Datum ergänzen
MATCH (n:Regesta)
WITH n
CALL (n) {
  SET
    n.isoStartDate =
      CASE
        WHEN n.startDate IS NOT NULL THEN date(n.startDate)
        ELSE null
      END,
    n.isoEndDate =
      CASE
        WHEN n.endDate IS NOT NULL THEN date(n.endDate)
        ELSE null
      END
} IN TRANSACTIONS OF 100 ROWS;

// URLs für Regesten erstellen
MATCH (reg:Regesta)
WHERE reg.regid IS NOT NULL
WITH reg
CALL (reg) {
  SET reg.url = ("http://www.regesta-imperii.de/id/" + reg.regid)
} IN TRANSACTIONS OF 100 ROWS;

MATCH (reg:Regesta)
WHERE reg.persistentIdentifier IS NOT NULL
WITH reg
CALL (reg) {
  SET reg.url = ("http://www.regesta-imperii.de/id/" + reg.persistentIdentifier)
} IN TRANSACTIONS OF 100 ROWS;

// Literaturnetzwerk erstellen
MATCH (r:Regesta)
WHERE r.archivalHistory CONTAINS '<link href='
CALL (r) {
  UNWIND
    apoc.text.regexGroups(
      r.archivalHistory,
      '<link\\s+href="([^"]+)"[^>]*>(.*?)</link>'
    ) AS link

  MERGE (ref:Annotation {url: link[1], type: 'ri:literature'})
    ON CREATE SET
      ref :RegestaAnnotation,
      ref.uuid = randomUUID(),
      ref.url_label = link[2],
      ref.url_title = link[1]

  MERGE (r)-[:HAS_ANNOTATION]->(ref)
} IN TRANSACTIONS OF 1000 ROWS;

// regesten die über links mit "riregesten:" oder "reg:" referenziert sind verlinken.
MATCH (l:Annotation {type: 'a'})
WHERE
  l.`attribute:href` STARTS WITH 'riregesten:' OR
  l.`attribute:href` STARTS WITH 'reg:'
WITH l, split(l.`attribute:href`, ':')[1] AS identifier
MATCH (r:Regesta {exchangeIdentifier: identifier})
MERGE (l)-[rel:REFERS_TO]->(r)
RETURN count(rel);

// hyperlinks als url speichern
MATCH (l:Annotation {type: 'a'})
WHERE
  l.`attribute:href` STARTS WITH "http:" OR
  l.`attribute:href` STARTS WITH "https:"
CALL (l) {
  SET l.uri = l.`attribute:href`
} IN TRANSACTIONS OF 1000 ROWS;
