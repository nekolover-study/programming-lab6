#include <fstream>
#include <iostream>
#include <memory>
#include <postgresql/libpq-fe.h>
#include <string>
using namespace std;
int main(int argc, char **argv) try {
  if (argc > 2)
    throw invalid_argument("query 1..10");
  int selected = argc == 2 ? stoi(argv[1]) : 0;
  if (selected < 0 || selected > 10)
    throw invalid_argument("query 1..10");
  unique_ptr<PGconn, decltype(&PQfinish)> db(PQconnectdb(""), PQfinish);
  if (!db || PQstatus(db.get()) != CONNECTION_OK)
    throw runtime_error(db ? PQerrorMessage(db.get()) : "connection");
  ifstream file("sql/queries.sql");
  if (!file)
    throw runtime_error("sql/queries.sql");
  string sql;
  int i = 0;
  while (getline(file, sql, ';')) {
    if (sql.find_first_not_of(" \n\r\t") == string::npos)
      continue;
    ++i;
    if (selected && i != selected)
      continue;
    unique_ptr<PGresult, decltype(&PQclear)> r(PQexec(db.get(), sql.c_str()),
                                               PQclear);
    if (!r || PQresultStatus(r.get()) != PGRES_TUPLES_OK)
      throw runtime_error(PQerrorMessage(db.get()));
    cout << "Q" << i << "\n";
    for (int row = 0; row < PQntuples(r.get()); ++row) {
      for (int col = 0; col < PQnfields(r.get()); ++col)
        cout << (col ? " | " : "")
             << (PQgetisnull(r.get(), row, col)
                     ? "NULL"
                     : PQgetvalue(r.get(), row, col));
      cout << "\n";
    }
  }
  if (i != 10)
    throw runtime_error("expected 10 queries");
} catch (const exception &e) {
  cerr << e.what() << endl;
  return 1;
}
