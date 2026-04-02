// AuraDB import template
// Replace https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j with the HTTPS folder that hosts all CSV files.
// Example:
//   https://raw.githubusercontent.com/<user>/<repo>/main/neo4j

// === Constraints ===
CREATE CONSTRAINT topic_id IF NOT EXISTS FOR (t:Topic) REQUIRE t.id IS UNIQUE;
CREATE CONSTRAINT question_id IF NOT EXISTS FOR (q:Question) REQUIRE q.id IS UNIQUE;
CREATE CONSTRAINT method_id IF NOT EXISTS FOR (m:Method) REQUIRE m.id IS UNIQUE;
CREATE CONSTRAINT domain_name IF NOT EXISTS FOR (d:Domain) REQUIRE d.name IS UNIQUE;
CREATE CONSTRAINT module_code IF NOT EXISTS FOR (m:Module) REQUIRE m.code IS UNIQUE;

// === Nodes ===
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j/topics.csv' AS row
MERGE (t:Topic {id: row.id})
SET t.name = row.name,
    t.domain = row.domain,
    t.module = row.module,
    t.description = row.description,
    t.curriculum_ref = row.curriculum_ref,
    t.cognitive_level = row.cognitive_level,
    t.level = row.level,
    t.sort_order = toInteger(row.sort_order);

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j/domains.csv' AS row
MERGE (d:Domain {name: row.name});

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j/modules.csv' AS row
MERGE (m:Module {code: row.code})
SET m.name = row.name;

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j/questions.csv' AS row
MERGE (q:Question {id: row.id})
SET q.year = toInteger(row.year),
    q.paper = row.paper,
    q.question_number = toInteger(row.question_number),
    q.question_type = row.question_type,
    q.difficulty = toInteger(row.difficulty),
    q.score = toInteger(row.score);

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j/methods.csv' AS row
MERGE (m:Method {id: row.id})
SET m.name = row.name,
    m.description = row.description;

// === Hierarchy edges ===
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j/domain_topics.csv' AS row
MATCH (d:Domain {name: row.domain})
MATCH (t:Topic {id: row.topic_id})
MERGE (d)-[:CONTAINS]->(t);

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j/module_topics.csv' AS row
MATCH (m:Module {code: row.module})
MATCH (t:Topic {id: row.topic_id})
MERGE (m)-[:CONTAINS]->(t);

// === Topic edges ===
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j/topic_prerequisites.csv' AS row
MATCH (a:Topic {id: row.from_topic})
MATCH (b:Topic {id: row.to_topic})
MERGE (a)-[r:PREREQUISITE]->(b)
SET r.strength = row.strength, r.note = row.note;

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j/topic_relations.csv' AS row
MATCH (a:Topic {id: row.topic_a})
MATCH (b:Topic {id: row.topic_b})
MERGE (a)-[r:RELATES_TO]->(b)
SET r.relation_type = row.relation_type, r.note = row.note;

// === Question ↔ Topic / Method ===
LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j/question_topics.csv' AS row
MATCH (q:Question {id: row.question_id})
MATCH (t:Topic {id: row.topic_id})
MERGE (q)-[r:TESTS]->(t)
SET r.is_primary = (row.is_primary = 'true');

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/deyuiii395/Neo4j_test/main/neo4j/question_methods.csv' AS row
MATCH (q:Question {id: row.question_id})
MATCH (m:Method {id: row.method_id})
MERGE (q)-[:USES_METHOD]->(m);
