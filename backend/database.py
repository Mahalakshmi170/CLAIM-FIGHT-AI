import ssl
from pathlib import Path
from urllib.parse import urlsplit, unquote

import pg8000.dbapi


class DictCursor:
    def __init__(self, cursor):
        self.cursor = cursor

    @property
    def rowcount(self):
        return self.cursor.rowcount

    def execute(self, sql, params=()):
        sql = sql.replace("?", "%s")
        self.cursor.execute(sql, params)
        return self

    def fetchone(self):
        row = self.cursor.fetchone()
        if row is None:
            return None
        columns = [column[0] for column in self.cursor.description]
        return dict(zip(columns, row))

    def fetchall(self):
        rows = self.cursor.fetchall()
        columns = [column[0] for column in self.cursor.description]
        return [dict(zip(columns, row)) for row in rows]


class PostgresConnection:
    def __init__(self, connection):
        self.connection = connection

    def execute(self, sql, params=()):
        cursor = DictCursor(self.connection.cursor())
        return cursor.execute(sql, params)

    def commit(self):
        self.connection.commit()

    def close(self):
        self.connection.close()


def connect_postgres(database_url):
    parsed = urlsplit(database_url)

    if parsed.scheme not in ("postgresql", "postgres"):
        raise ValueError("Invalid PostgreSQL DATABASE_URL")

    connection = pg8000.dbapi.connect(
        user=unquote(parsed.username or ""),
        password=unquote(parsed.password or ""),
        host=parsed.hostname,
        port=parsed.port or 5432,
        database=parsed.path.lstrip("/"),
        ssl_context=ssl.create_default_context(
            cafile=str(Path(__file__).with_name("prod-ca-2021.crt"))
        ),
    )

    return PostgresConnection(connection)
