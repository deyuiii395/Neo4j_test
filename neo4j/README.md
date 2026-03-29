# Neo4j Export (知识图谱)

本目录由导出脚本生成 CSV 与 `neo4j-import.cypher`，用于把 PostgreSQL 的图谱数据导入 Neo4j。

## 1) 生成导出文件

在 `server/` 目录执行：

```bash
npm run export-neo4j
```

将生成：
- `topics.csv` / `questions.csv` / `methods.csv`
- `topic_prerequisites.csv` / `topic_relations.csv`
- `question_topics.csv` / `question_methods.csv`
- `domains.csv` / `modules.csv` / `domain_topics.csv` / `module_topics.csv`
- `neo4j-import.cypher`

## 2) Neo4j Desktop 导入

1. 将 CSV 与 `neo4j-import.cypher` 复制到 Neo4j Desktop 数据库的 `import/` 目录。
2. 在 Neo4j Browser 中执行 `neo4j-import.cypher` 的全部语句。

## 3) AuraDB 导入

AuraDB 不支持本地 `file:///`，请把 CSV 上传到可访问的 URL，
并使用 `neo4j-import-aura.cypher`（把 `{{BASE_URL}}` 替换为你的 HTTPS 目录地址）。

示例（GitHub Raw）：
```
https://raw.githubusercontent.com/<user>/<repo>/main/neo4j
```

然后在 Aura 的 Query 中执行 `neo4j-import-aura.cypher`。

## 4) 数据更新与维护建议

推荐两种策略：

1. 全量刷新（小规模时最稳）  
   - 先执行：`MATCH (n) DETACH DELETE n;`  
   - 再执行 `neo4j-import.cypher`

2. 增量更新  
   - 直接重新执行 `neo4j-import.cypher`（全部使用 `MERGE`，可幂等）  
   - 注意：已删除的数据不会自动从 Neo4j 清掉

若后续补全 `question_topics` 标注，只需重新导出并重复导入即可生效。
