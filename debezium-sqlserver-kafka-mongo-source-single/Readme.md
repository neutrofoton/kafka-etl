# Step

1. Setup database
    ```sql
    -- Step 1
    USE AppDb;

    -- Step 2
    EXEC sys.sp_cdc_enable_db;

    -- Step 3
    CREATE TABLE Customers (
    Id INT PRIMARY KEY,
    Name NVARCHAR(100),
    Email NVARCHAR(100)
    );

    -- Step 4
    EXEC sys.sp_cdc_enable_table
    @source_schema = 'dbo',
    @source_name   = 'Customers',
    @role_name     = NULL;
    ```

2. Setup dbseum sql database
    ```bash
    curl -X POST http://localhost:8083/connectors \
    -H "Content-Type: application/json" \
    -d @connectors/sqlserver-source.json
    ```

3. Check CDC
    - Cek CDC DB:
        ```sql
        SELECT name, is_cdc_enabled FROM sys.databases;

        #output
        AppDb | 1
        ```
    - Cek CDC table:
        ```sql
        SELECT name, is_tracked_by_cdc FROM sys.tables;

        # output
        Customers | 1
        ```

4. Check source connector running
    ```bash
    curl http://localhost:8083/connectors/sqlserver-source/status

    {"name":"sqlserver-source","connector":{"state":"RUNNING","worker_id":"172.18.0.6:8083"},"tasks":[{"id":0,"state":"RUNNING","worker_id":"172.18.0.6:8083"}],"type":"source"}%      
    ```

5. Trigger CDC Event
    ```sql
    INSERT INTO Customers VALUES (1,'Junaidi','junaidi@mail.com');
    ```

6. Pastikan topic kafka terbentuk
    ```bash
    sudo docker exec -it debezium-sqlserver-kafka-mongo-prod-kafka-1 \
        kafka-topics --bootstrap-server kafka:9092 --list

    # output
    __consumer_offsets
    _connect_configs
    _connect_offsets
    _connect_status
    _schemahistory.sqlserver
    dbserver.AppDb.dbo.Customers #<<<----- ini expectasi kita

    ```

7. Lihat Event Kafka (BUKTI CDC)
    ```bash
    sudo docker exec -it debezium-sqlserver-kafka-mongo-prod-kafka-1 \
    kafka-console-consumer \
    --bootstrap-server kafka:9092 \
    --topic dbserver.AppDb.dbo.Customers \
    --from-beginning

    # output
    {"schema":{"type":"struct","fields":[{"type":"struct","fields":[{"type":"int32","optional":false,"field":"Id"},{"type":"string","optional":true,"field":"Name"},{"type":"string","optional":true,"field":"Email"}],"optional":true,"name":"dbserver.AppDb.dbo.Customers.Value","field":"before"},{"type":"struct","fields":[{"type":"int32","optional":false,"field":"Id"},{"type":"string","optional":true,"field":"Name"},{"type":"string","optional":true,"field":"Email"}],"optional":true,"name":"dbserver.AppDb.dbo.Customers.Value","field":"after"},{"type":"struct","fields":[{"type":"string","optional":false,"field":"version"},{"type":"string","optional":false,"field":"connector"},{"type":"string","optional":false,"field":"name"},{"type":"int64","optional":false,"field":"ts_ms"},{"type":"string","optional":true,"name":"io.debezium.data.Enum","version":1,"parameters":{"allowed":"true,last,false,incremental"},"default":"false","field":"snapshot"},{"type":"string","optional":false,"field":"db"},{"type":"string","optional":true,"field":"sequence"},{"type":"string","optional":false,"field":"schema"},{"type":"string","optional":false,"field":"table"},{"type":"string","optional":true,"field":"change_lsn"},{"type":"string","optional":true,"field":"commit_lsn"},{"type":"int64","optional":true,"field":"event_serial_no"}],"optional":false,"name":"io.debezium.connector.sqlserver.Source","field":"source"},{"type":"string","optional":false,"field":"op"},{"type":"int64","optional":true,"field":"ts_ms"},{"type":"struct","fields":[{"type":"string","optional":false,"field":"id"},{"type":"int64","optional":false,"field":"total_order"},{"type":"int64","optional":false,"field":"data_collection_order"}],"optional":true,"name":"event.block","version":1,"field":"transaction"}],"optional":false,"name":"dbserver.AppDb.dbo.Customers.Envelope","version":1},"payload":{"before":null,"after":{"Id":1,"Name":"Junaidi","Email":"junaidi@mail.com"},"source":{"version":"2.5.4.Final","connector":"sqlserver","name":"dbserver","ts_ms":1769594712663,"snapshot":"false","db":"AppDb","sequence":null,"schema":"dbo","table":"Customers","change_lsn":"0000002c:00000970:0020","commit_lsn":"0000002c:00000970:0021","event_serial_no":1},"op":"c","ts_ms":1769594713804,"transaction":null}}
    ```

    Tanda sukses
    ```json
    after":{"Id":1,"Name":"Junaidi","Email":"junaidi@mail.com"}
    ```

8. Register MongoDB Sink Connector

8. Sink Connector Mongo RUNNING


# Troubleshoot

1. Warning saat execute step 4
    ```
    Changed database context to 'AppDb'.
    Update mask evaluation will be disabled in net_changes_function because the CLR configuration option is disabled.
    SQLServerAgent is not currently running so it cannot be notified of this action.
    SQLServerAgent is not currently running so it cannot be notified of this action.
    SQLServerAgent is not currently running so it cannot be notified of this action.
    SQLServerAgent is not currently running so it cannot be notified of this action.
    ```

    ```bash
    sudo docker exec -it debezium-sqlserver-kafka-mongo-prod-sqlserver-1 bash

    mssql@73430632852e:/$ /opt/mssql/bin/mssql-conf set sqlagent.enabled true
    mssql@73430632852e: exit

    sudo docker compose restart sqlserver
    ```