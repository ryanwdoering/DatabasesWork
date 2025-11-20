var express = require('express');
var mysql = require('./dbcon.js');
var bodyParser = require('body-parser');
var session = require('express-session');
var path = require('path');

var app = express();
var handlebars = require('express-handlebars').create({defaultLayout:'main'});

app.engine('handlebars', handlebars.engine);
app.set('view engine', 'handlebars');
app.set('port', process.argv[2]);

app.use(bodyParser.urlencoded({ extended: false }));
app.use(session({ secret: 'superSecret', resave: false, saveUninitialized: true }));
app.use(express.static(path.join(__dirname, 'public'))); // Serve static files from 'public' directory

// Home Page
app.get('/', function(req, res, next) {
  res.render('home', { loggedIn: !!req.session.user_id });
});

// User Registration Page
app.get('/register', function(req, res, next) {
  res.render('register');
});

// User Registration
app.post('/register', function(req, res, next) {
  var { username, password, email } = req.body;
  var join_date = new Date();
  
  mysql.pool.query('INSERT INTO Users (username, password, email, join_date) VALUES (?, ?, ?, ?)', 
    [username, password, email, join_date], 
    function(err, result) {
      if (err) {
        next(err);
        return;
      }
      res.redirect('/');
  });
});

// User Login Page
app.get('/login', function(req, res, next) {
  res.render('login');
});

// User Login
app.post('/login', function(req, res, next) {
  var { username, password } = req.body;
  
  mysql.pool.query('SELECT * FROM Users WHERE username = ?', [username], function(err, rows, fields) {
    if (err) {
      next(err);
      return;
    }
    if (rows.length > 0 && rows[0].password === password) {
      req.session.user_id = rows[0].user_id;
      res.redirect('/movies');
    } else {
      res.send('Invalid username or password');
    }
  });
});

// User Logout
app.get('/logout', function(req, res, next) {
  req.session.destroy();
  res.redirect('/');
});

// Movie Listings
app.get('/movies', function(req, res, next) {
  const query = `
    SELECT m.*, get_average_rating(m.movie_id) AS avg_rating
    FROM Movies m;
  `;
  mysql.pool.query(query, function(err, rows, fields) {
    if (err) {
      next(err);
      return;
    }
    var context = { movies: rows, loggedIn: !!req.session.user_id };
    res.render('movies', context);
  });
});

// Add Review Page
app.get('/add_review/:movie_id', function(req, res, next) {
  if (!req.session.user_id) {
    res.redirect('/login');
    return;
  }
  var movie_id = req.params.movie_id;
  mysql.pool.query('SELECT * FROM Movies WHERE movie_id = ?', [movie_id], function(err, rows, fields) {
    if (err) {
      next(err);
      return;
    }
    if (rows.length > 0) {
      var context = { movie: rows[0], loggedIn: !!req.session.user_id };
      res.render('add_review', context);
    } else {
      res.status(404).send('Movie not found');
    }
  });
});

// Add Review
app.post('/add_review', function(req, res, next) {
  var { movie_id, rating, review_text } = req.body;
  var review_date = new Date();
  var user_id = req.session.user_id;
  
  mysql.pool.query('INSERT INTO Reviews (user_id, movie_id, rating, review_text, review_date) VALUES (?, ?, ?, ?, ?)', 
    [user_id, movie_id, rating, review_text, review_date], 
    function(err, result) {
      if (err) {
        next(err);
        return;
      }

      // Remove from watchlist
      mysql.pool.query('DELETE FROM Watchlist WHERE user_id = ? AND movie_id = ?', 
        [user_id, movie_id], 
        function(err, result) {
          if (err) {
            next(err);
            return;
          }
          res.redirect('/reviews/' + movie_id);
      });
  });
});

// Add Rating Page
app.get('/add_rating/:movie_id', function(req, res, next) {
  if (!req.session.user_id) {
    res.redirect('/login');
    return;
  }
  var movie_id = req.params.movie_id;
  mysql.pool.query('SELECT * FROM Movies WHERE movie_id = ?', [movie_id], function(err, rows, fields) {
    if (err) {
      next(err);
      return;
    }
    if (rows.length > 0) {
      var context = { movie: rows[0], loggedIn: !!req.session.user_id };
      res.render('add_rating', context);
    } else {
      res.status(404).send('Movie not found');
    }
  });
});

// Add Rating
app.post('/add_rating', function(req, res, next) {
  var { movie_id, rating } = req.body;
  var user_id = req.session.user_id;
  
  mysql.pool.query('INSERT INTO Ratings (user_id, movie_id, rating_value) VALUES (?, ?, ?)', 
    [user_id, movie_id, rating], 
    function(err, result) {
      if (err) {
        next(err);
        return;
      }

      // Remove from watchlist
      mysql.pool.query('DELETE FROM Watchlist WHERE user_id = ? AND movie_id = ?', 
        [user_id, movie_id], 
        function(err, result) {
          if (err) {
            next(err);
            return;
          }
          res.redirect('/movies');
      });
  });
});

// Display Reviews and Allow Writing Reviews
app.get('/reviews/:movie_id', function(req, res, next) {
  var movie_id = req.params.movie_id;
  mysql.pool.query('SELECT r.review_text, r.rating, u.username, m.title FROM Reviews r JOIN Users u ON r.user_id = u.user_id JOIN Movies m ON r.movie_id = m.movie_id WHERE r.movie_id = ?', 
    [movie_id], function(err, rows, fields) {
      if (err) {
        next(err);
        return;
      }
      var context = { reviews: rows, movie_id: movie_id, loggedIn: !!req.session.user_id };
      res.render('reviews', context);
  });
});

// Add Movie to Watchlist
app.post('/add_to_watchlist', function(req, res, next) {
  var { movie_id } = req.body;
  var user_id = req.session.user_id;
  var added_date = new Date();
  
  if (!user_id) {
    res.redirect('/login');
    return;
  }

  mysql.pool.query('INSERT INTO Watchlist (user_id, movie_id, added_date) VALUES (?, ?, ?)', 
    [user_id, movie_id, added_date], 
    function(err, result) {
      if (err) {
        console.error(err);  // Log the error for debugging
        next(err);
        return;
      }
      res.redirect('/watchlist');
  });
});

// Remove Movie from Watchlist
app.post('/remove_from_watchlist', function(req, res, next) {
  var { watchlist_id } = req.body;
  
  mysql.pool.query('DELETE FROM Watchlist WHERE watchlist_id = ?', 
    [watchlist_id], 
    function(err, result) {
      if (err) {
        console.error(err);  // Log the error for debugging
        next(err);
        return;
      }
      res.redirect('/watchlist');
  });
});

// View Watchlist
app.get('/watchlist', function(req, res, next) {
  if (!req.session.user_id) {
    res.redirect('/login');
    return;
  }
  var user_id = req.session.user_id;
  mysql.pool.query('SELECT w.*, m.title, m.director FROM Watchlist w JOIN Movies m ON w.movie_id = m.movie_id WHERE w.user_id = ?', 
    [user_id], function(err, rows, fields) {
      if (err) {
        next(err);
        return;
      }
      var context = { watchlist: rows, loggedIn: !!req.session.user_id };
      res.render('watchlist', context);
  });
});

// User Info Page
app.get('/user_info', function(req, res, next) {
  if (!req.session.user_id) {
    res.redirect('/login');
    return;
  }
  var user_id = req.session.user_id;
  mysql.pool.query('SELECT r.*, m.title FROM Ratings r JOIN Movies m ON r.movie_id = m.movie_id WHERE r.user_id = ?', 
    [user_id], function(err, rows, fields) {
      if (err) {
        next(err);
        return;
      }
      var context = { ratings: rows, loggedIn: !!req.session.user_id };
      res.render('user_info', context);
  });
});

// Update Rating
app.post('/update_rating', function(req, res, next) {
  var { user_id, movie_id, rating_value } = req.body;
  
  mysql.pool.query('UPDATE Ratings SET rating_value = ? WHERE user_id = ? AND movie_id = ?', 
    [rating_value, user_id, movie_id], 
    function(err, result) {
      if (err) {
        next(err);
        return;
      }
      res.redirect('/user_info');
  });
});

// Error Handling
app.use(function(req, res) {
  res.status(404);
  res.render('404');
});

app.use(function(err, req, res, next) {
  console.error(err.stack);
  res.status(500);
  res.render('500');
});

app.listen(app.get('port'), function() {
  console.log('Express started on http://localhost:' + app.get('port') + '; press Ctrl-C to terminate.');
});