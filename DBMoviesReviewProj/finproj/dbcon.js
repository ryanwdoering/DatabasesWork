var mysql = require('mysql');
var pool = mysql.createPool({
  connectionLimit : 10,
  host            : 'classmysql.engr.oregonstate.edu',
  user            : 'cs340_doerinry',
  password        : '2411',
  database        : 'cs340_doerinry'
});

module.exports.pool = pool;
