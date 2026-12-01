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
  SET collection.label = CASE
    WHEN collection:Witness
    THEN 'Textzeuge'

    ELSE ''
  END
} IN TRANSACTIONS OF 1000 ROWS

RETURN count(*) AS updatedCollections;

// [STEP F03a] Convert startIndex/endIndex to selector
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

// [STEP F03b] Check: Any remaining Annotations with startIndex/endIndex? Should be 0.
// Anything left here could not be converted and still has its original values.
:auto
MATCH (a:Annotation)
WHERE a.startIndex IS NOT NULL OR a.endIndex IS NOT NULL
RETURN count(a) AS remainingWithIndices;

// [STEP F04a] Convert Date properties to date strings (yyyy-mm-dd)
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

// [STEP F04b] Check: Any remaining Date properties? Should be 0.
:auto
MATCH (node)
UNWIND keys(node) AS key
WITH node, key
WHERE valueType(node[key]) IN ['DATE', 'DATE NOT NULL']
RETURN count(*) AS remainingDateProperties;

