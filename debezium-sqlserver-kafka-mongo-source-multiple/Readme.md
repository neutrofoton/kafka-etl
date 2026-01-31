# Knowledge
- High Level Flow
    ```
    SQL Server (CDC)
    ├── Common.Product
    ├── Common.ProductCategory
    └── Sales.TransDetail
            │
            ▼
    Debezium SQL Server Connector
            │
            ▼
    Kafka Topics (Avro + Schema Registry)
            │
            ▼
    Kafka Streams (Exactly Once)
            │
            ▼
    Kafka Topic: sales.projection
            │
            ▼
    MongoDB Sink Connector

    ```
- Infra Project Structure

    ```
    infra/
    ├── docker-compose.yml
    ├── debezium/
    │    ├── product-connector.json
    │    ├── category-connector.json
    │    └── trans-connector.json
    └── mongo/

    ```

- Sales Stream
    ```
    sales-projection-stream/
    ├── pom.xml
    └── src/main/java/com/example/stream
        ├── Application.java
        ├── config/
        │    └── StreamConfig.java
        ├── model/
        │    ├── Product.java
        │    ├── ProductCategory.java
        │    ├── TransDetail.java
        │    └── SalesProjection.java
        ├── serde/
        │    └── JsonSerde.java
        └── topology/
            └── SalesTopology.java
    ```

- SQL Event
    | SQL Event          | Kafka     | Mongo            |
    | ------------------ | --------- | ---------------- |
    | DELETE TransDetail | Tombstone | Document deleted |
    | UPDATE Product     | Recompute | Auto update      |
    | UPDATE Category    | Recompute | Auto update      |

- Struktur Topic Kafka
    | Topic                     | Key            | Value                 |
    | ------------------------- | -------------- | --------------------- |
    | `common.product`          | `ProductCode`  | Product JSON          |
    | `common.product_category` | `CategoryCode` | Category JSON         |
    | `sales.trans_detail`      | `TransCode`    | TransDetail JSON      |
    | `sales.projection`        | `TransCode`    | Final Projection JSON |


- Target MongoDB projection
    ```json
    {
        "_id": "TRX-20260129-001",
        "transCode": "TRX-20260129-001",
        "transDate": "2026-01-29",
        "productCode": "P001",
        "productName": "iPhone 15",
        "productCategoryCode": "C01",
        "productCategoryName": "Smartphone"
    }
    ```
    
# Steps
- Run docker
    ```bash
    ```


- Register Debezium Connector 
    ```bash
    cd debezium

    curl -X POST http://localhost:8083/connectors \
    -H "Content-Type: application/json" \
    -d @debezium/product-connector.json

    curl -X POST http://localhost:8083/connectors \
    -H "Content-Type: application/json" \
    -d @debezium/category-connector.json

    curl -X POST http://localhost:8083/connectors \
    -H "Content-Type: application/json" \
    -d @debezium/trans-connector.json
    ```

    Check status
    ```bash
    curl http://localhost:8083/connectors?expand=status
    ```


# Test
- Insert data
    - SQL Server
        ```sql
        INSERT INTO Common.dbo.ProductCategory VALUES ('C01','Smartphone',GETDATE());
        INSERT INTO Common.dbo.Product VALUES ('P01','iPhone 15','C01',GETDATE());

        INSERT INTO Sales.dbo.TransDetail VALUES ('TRX-001','2026-01-29','P01',GETDATE());
        ```
    - MongoDB
        ```java
        mongosh -u admin -p admin123
        use sales
        db.projection.find().pretty()

        ```