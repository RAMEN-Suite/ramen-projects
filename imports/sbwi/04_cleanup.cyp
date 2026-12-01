// [STEP F01] Set missing UUIDs on all nodes
:auto
MATCH (node)
WHERE node.uuid IS NULL
   OR trim(toString(node.uuid)) = ''

CALL (node) {
  SET node.uuid = randomUUID()
} IN TRANSACTIONS OF 1000 ROWS

RETURN count(*) AS updatedNodes;


// [STEP F02] Set missing Collection labels
:auto
MATCH (collection:Collection)
WHERE collection.label IS NULL
   OR trim(toString(collection.label)) = ''

CALL (collection) {
  SET collection.label = collection.uuid
} IN TRANSACTIONS OF 1000 ROWS

RETURN count(*) AS updatedCollections;


// [STEP F03] Move table start indexes behind preceding headings
:auto
MATCH (content:Content)-[:HAS_ANNOTATION]->(
  table:Annotation {
    type: 'table'
  }
)

MATCH (content)-[:HAS_ANNOTATION]->(
  heading:Annotation {
    type: 'head'
  }
)

WHERE heading.startIndex = table.startIndex
  AND heading.endIndex IS NOT NULL
  AND table.endIndex IS NOT NULL
  AND heading.endIndex < table.endIndex

WITH
  table,
  max(heading.endIndex) AS headingEnd

CALL (
  table,
  headingEnd
) {
  SET table.startIndex = headingEnd + 1
} IN TRANSACTIONS OF 1000 ROWS

RETURN count(*) AS updatedTableAnnotations;


// [STEP F04] Move list start indexes behind preceding headings
:auto
MATCH (content:Content)-[:HAS_ANNOTATION]->(
  list:Annotation {
    type: 'list'
  }
)

MATCH (content)-[:HAS_ANNOTATION]->(
  heading:Annotation {
    type: 'head'
  }
)

WHERE heading.startIndex = list.startIndex
  AND heading.endIndex IS NOT NULL
  AND list.endIndex IS NOT NULL
  AND heading.endIndex < list.endIndex

WITH
  list,
  max(heading.endIndex) AS headingEnd

CALL (
  list,
  headingEnd
) {
  SET list.startIndex = headingEnd + 1
} IN TRANSACTIONS OF 1000 ROWS

RETURN count(*) AS updatedListAnnotations;

// [STEP F05a] Convert startIndex/endIndex to selector
:auto
MATCH (a:Annotation)
WHERE a.startIndex IS NOT NULL AND a.endIndex IS NOT NULL

CALL (a) {
  WITH 
    a, 
    toInteger(a.startIndex) AS s, 
    toInteger(a.endIndex) AS e
  WHERE s IS NOT NULL AND e IS NOT NULL
  SET a.selector = '{"type":"TextPositionSelector","start":' + toString(s) + ',"end":' + toString(e) + '}'
  REMOVE a.startIndex, a.endIndex
} IN TRANSACTIONS OF 10000 ROWS;

// [STEP F05b] Check: Any remaining Annotations with startIndex/endIndex? Should be 0.
// Anything left here could not be converted and still has its original values.
:auto
MATCH (a:Annotation)
WHERE a.startIndex IS NOT NULL OR a.endIndex IS NOT NULL
RETURN count(a) AS remainingWithIndices;

// [STEP F06a] Convert Date properties to date strings (yyyy-mm-dd)
:auto
MATCH (node)
WITH
  node,
  [key IN keys(node) WHERE valueType(node[key]) IN ['DATE', 'DATE NOT NULL']] AS dateKeys
WHERE size(dateKeys) > 0

CALL (node, dateKeys) {
  FOREACH (key IN dateKeys |
    SET node[key] = toString(node[key])
  )
} IN TRANSACTIONS OF 1000 ROWS

RETURN count(*) AS updatedNodes;

// [STEP F06b] Check: Any remaining Date properties? Should be 0.
:auto
MATCH (node)
UNWIND keys(node) AS key
WITH node, key
WHERE valueType(node[key]) IN ['DATE', 'DATE NOT NULL']
RETURN count(*) AS remainingDateProperties;
