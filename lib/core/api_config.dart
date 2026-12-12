// TMDB settings.
// Put your own API key (v3 auth) here before running the app.
// Get it from themoviedb.org -> Settings -> API.
const String tmdbApiKey = '';

const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p/w500';

bool get hasApiKey => tmdbApiKey.trim().isNotEmpty;
