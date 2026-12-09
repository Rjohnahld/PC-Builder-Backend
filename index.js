const express = require('express');
const cors = require('cors');
require('dotenv').config();

const app = express();

app.use(cors());
app.set('view engine', 'ejs');

const productRouter = require('./routes/products');
const adminRouter = require('./routes/admin');

app.get('/', function (req, res) {
    res.json({ message: 'PC Builder API is alive' });
});

app.use('/api/products', [express.json()], productRouter);
app.use('/admin', [express.urlencoded({ extended: true })], adminRouter);

app.listen(3001, function () {
    console.log('Server is running on port 3001');
});