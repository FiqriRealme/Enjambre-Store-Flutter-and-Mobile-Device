const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const cors = require('cors');
require('dotenv').config();

const passport = require('passport');
const GoogleStrategy = require('passport-google-oauth20').Strategy;
const session = require('express-session');

const app = express();

app.use(express.json());

const allowedOrigins = [
    'http://localhost:5500',
    'http://127.0.0.1:5500',
    /^http:\/\/localhost:\d+$/,
    /^http:\/\/127\.0\.0\.1:\d+$/
];

app.use(cors({
    origin: (origin, callback) => {
        if (!origin) return callback(null, true);
        const isAllowed = allowedOrigins.some((rule) => {
            if (rule instanceof RegExp) return rule.test(origin);
            return rule === origin;
        });
        return isAllowed ? callback(null, true) : callback(new Error('CORS blocked for this origin'));
    },
    credentials: true
}));

const hash = bcrypt.hashSync('zivelamunich', 10);
let users = [{ username: 'hitlerkusuma', password: hash }];

app.use(session({
    secret: 'googleoauthsecret',
    resave: false,
    saveUninitialized: true
}));

app.use(passport.initialize());
app.use(passport.session());

passport.use(new GoogleStrategy({
    clientID: process.env.GOOGLE_CLIENT_ID,
    clientSecret: process.env.GOOGLE_CLIENT_SECRET,
    callbackURL: process.env.GOOGLE_CALLBACK_URL || 'http://localhost:5000/auth/google/callback'
},
(accessToken, refreshToken, profile, done) => {
    const username = profile.displayName;
    const existingUser = users.find((u) => u.username === username);
    if (existingUser) return done(null, existingUser);

    const newUser = { username, password: '' };
    users.push(newUser);
    return done(null, newUser);
}));

passport.serializeUser((user, done) => done(null, user));
passport.deserializeUser((user, done) => done(null, user));

const ratingsByTitle = {
    'The Last of Us Part II': { metacritic: 93, openCritic: 94, steamPositive: 79, steamReviews: 22451, ageRating: '18+', violence: 'Strong Violence', developer: 'Naughty Dog', publisher: 'PlayStation Studios', releaseDate: '2020-06-19' },
    'Spider-Man Miles Morales': { metacritic: 85, openCritic: 84, steamPositive: 88, steamReviews: 19103, ageRating: '16+', violence: 'Mild Violence', developer: 'Insomniac Games', publisher: 'PlayStation Studios', releaseDate: '2022-11-18' },
    'Elden Ring': { metacritic: 96, openCritic: 95, steamPositive: 92, steamReviews: 651872, ageRating: '16+', violence: 'Fantasy Violence', developer: 'FromSoftware', publisher: 'Bandai Namco', releaseDate: '2022-02-25' },
    'Cyberpunk 2077': { metacritic: 86, openCritic: 84, steamPositive: 84, steamReviews: 756981, ageRating: '18+', violence: 'Strong Language', developer: 'CD PROJEKT RED', publisher: 'CD PROJEKT RED', releaseDate: '2020-12-10' },
    'Baldur\'s Gate 3': { metacritic: 96, openCritic: 96, steamPositive: 96, steamReviews: 619202, ageRating: '18+', violence: 'Blood and Gore', developer: 'Larian Studios', publisher: 'Larian Studios', releaseDate: '2023-08-03' }
};

const defaultRating = { metacritic: 84, openCritic: 82, steamPositive: 86, steamReviews: 15432, ageRating: '16+', violence: 'Strong Violence', developer: 'Enjambre Partner Studio', publisher: 'Enjambre Publishing', releaseDate: '2024-10-10' };

const baseGames = [
    { id: 1, title: 'The Last of Us Part II', price: 800000, genre: 'Action', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1888510/header.jpg', gameplayScreenshots: ['https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1888510/ss_8256f2fcd8cd4a9f2f573f30f91cdb87d0ed6f71.1920x1080.jpg', 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1888510/ss_c42c5f87451f9f8d0f4d30d5186444f14f0b0ec7.1920x1080.jpg'] },
    { id: 2, title: 'Spider-Man Miles Morales', price: 729000, genre: 'Action', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1817190/header.jpg' },
    { id: 3, title: 'Elden Ring', price: 599000, genre: 'RPG', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1245620/header.jpg' },
    { id: 4, title: 'Cyberpunk 2077', price: 699999, genre: 'Open World', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1091500/header.jpg' },
    { id: 5, title: 'God of War Ragnarok', price: 879000, genre: 'Action', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/2322010/header.jpg' },
    { id: 6, title: 'Red Dead Redemption 2', price: 640000, genre: 'Adventure', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1174180/header.jpg' },
    { id: 7, title: 'Resident Evil 4 Remake', price: 830000, genre: 'Horror', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/2050650/header.jpg' },
    { id: 8, title: 'Hogwarts Legacy', price: 799000, genre: 'Fantasy', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1559650/header.jpg' },
    { id: 9, title: 'Baldur\'s Gate 3', price: 699000, genre: 'RPG', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1086940/header.jpg' },
    { id: 10, title: 'Ghost of Tsushima', price: 879000, genre: 'Open World', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/2215430/header.jpg' },
    { id: 11, title: 'Grand Theft Auto V', price: 400000, genre: 'Action', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/271590/header.jpg' },
    { id: 12, title: 'Final Fantasy VII Rebirth', price: 900000, genre: 'RPG', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/2124490/header.jpg' },
    { id: 13, title: 'Sekiro: Shadows Die Twice', price: 890000, genre: 'Action', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/814380/header.jpg' },
    { id: 14, title: 'Forza Horizon 5', price: 699000, genre: 'Racing', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1551360/header.jpg' },
    { id: 15, title: 'Dying Light 2', price: 849000, genre: 'Zombies', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/534380/header.jpg' },
    { id: 16, title: 'Stardew Valley', price: 115999, genre: 'Simulator', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/413150/header.jpg' },
    { id: 17, title: 'Black Myth: Wukong', price: 699000, genre: 'Action', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/2358720/header.jpg' },
    { id: 18, title: 'Street Fighter 6', price: 830999, genre: 'Fighting', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1364780/header.jpg' },
    { id: 19, title: 'Tekken 8', price: 999000, genre: 'Fighting', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1778820/header.jpg' },
    { id: 20, title: 'Monster Hunter Wilds', price: 899000, genre: 'RPG', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/2246340/header.jpg' },
    { id: 21, title: 'The Witcher 3: Wild Hunt', price: 360000, genre: 'RPG', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/292030/header.jpg' },
    { id: 22, title: 'Horizon Zero Dawn', price: 729000, genre: 'Open World', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1151640/header.jpg' },
    { id: 23, title: 'Call of Duty: Black Ops 6', price: 1000000, genre: 'FPS', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/2933620/header.jpg' },
    { id: 24, title: 'Minecraft Dungeons', price: 280000, genre: 'Adventure', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1672970/header.jpg' },
    { id: 25, title: 'Assassin\'s Creed Mirage', price: 589000, genre: 'Stealth', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/2892180/header.jpg' },
    { id: 26, title: 'Starfield', price: 1000000, genre: 'Sci-Fi', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1716740/header.jpg' },
    { id: 27, title: 'EA SPORTS FC 25', price: 759000, genre: 'Sports', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/2669320/header.jpg' },
    { id: 28, title: 'Persona 5 Royal', price: 798000, genre: 'JRPG', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1687950/header.jpg' },
    { id: 29, title: 'Dark Souls III', price: 587000, genre: 'Action', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/374320/header.jpg' },
    { id: 30, title: 'Terraria', price: 90000, genre: 'Sandbox', image: 'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/105600/header.jpg' }
];

const games = baseGames.map((g) => {
    const rating = ratingsByTitle[g.title] || defaultRating;
    return {
        ...g,
        description: `${g.title} menghadirkan pengalaman ${g.genre} premium dengan kualitas visual tinggi dan komunitas aktif.`,
        ...rating
    };
});

const verifyGoogleIdToken = async (idToken) => {
    const response = await fetch(`https://oauth2.googleapis.com/tokeninfo?id_token=${idToken}`);
    if (!response.ok) throw new Error('Invalid Google token');

    const payload = await response.json();
    if (process.env.GOOGLE_CLIENT_ID && payload.aud !== process.env.GOOGLE_CLIENT_ID) {
        throw new Error('Google token audience mismatch');
    }

    return {
        username: payload.name || payload.email || 'Google User',
        email: payload.email || ''
    };
};

const authenticateToken = async (req, res, next) => {
    const authHeader = req.headers.authorization;
    const token = authHeader && authHeader.split(' ')[1];

    if (!token || token === 'guest') {
        req.user = { username: 'Guest' };
        return next();
    }

    try {
        req.user = jwt.verify(token, process.env.JWT_SECRET);
        return next();
    } catch (_) {
        try {
            req.user = await verifyGoogleIdToken(token);
            return next();
        } catch (_) {
            req.user = { username: 'Guest' };
            return next();
        }
    }
};

app.post('/api/login', async (req, res) => {
    const user = users.find((u) => u.username === req.body.username);
    if (!user || !(await bcrypt.compare(req.body.password, user.password))) {
        return res.status(401).send();
    }
    const token = jwt.sign({ username: user.username }, process.env.JWT_SECRET, { expiresIn: '1h' });
    return res.json({ token });
});

app.get('/api/health', (req, res) => {
    return res.json({ ok: true, message: 'Backend aktif di port 5000' });
});

app.get('/api/games', authenticateToken, (req, res) => {
    return res.json(games);
});

const PORT = process.env.PORT || 5000;

app.get('/auth/google/callback',
    passport.authenticate('google', { failureRedirect: '/' }),
    (req, res) => {
        const token = jwt.sign(
            { username: req.user.username },
            process.env.JWT_SECRET,
            { expiresIn: '1h' }
        );

        req.session.token = token;

        const redirectUrl = req.session.redirectUrl || 'http://localhost:5500/';
        req.session.redirectUrl = undefined;

        try {
            const target = new URL(redirectUrl);
            const allowedHost = target.hostname === '127.0.0.1' || target.hostname === 'localhost';
            if (!allowedHost) {
                return res.redirect('http://localhost:5500/');
            }

            target.searchParams.set('token', token);
            target.searchParams.set('username', req.user.username || 'Google User');
            return res.redirect(target.toString());
        } catch (_) {
            return res.redirect('http://localhost:5500/');
        }
    }
);

app.get('/auth/google', (req, res, next) => {
    const redirect = typeof req.query.redirect === 'string'
        ? req.query.redirect
        : 'http://localhost:5500/';

    try {
        const target = new URL(redirect);
        const allowedHost = target.hostname === '127.0.0.1' || target.hostname === 'localhost';
        req.session.redirectUrl = allowedHost ? redirect : 'http://localhost:5500/';
    } catch (_) {
        req.session.redirectUrl = 'http://localhost:5500/';
    }

    return passport.authenticate('google', {
        scope: ['profile', 'email']
    })(req, res, next);
});

app.get('/api/me', (req, res) => {
    if (!req.session.token) {
        return res.status(401).json({ error: 'Not logged in' });
    }

    return res.json({
        token: req.session.token,
        username: 'Google User'
    });
});

app.listen(PORT, () => console.log(`Active on ${PORT}`));
