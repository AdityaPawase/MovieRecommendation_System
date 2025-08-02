<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="jakarta.servlet.http.*, jakarta.servlet.*" %>
<%@ page import="org.json.*" %>
<%
    try {
        int movieId = Integer.parseInt(request.getParameter("id"));
        String apiKey = "bc9d6c9e05d6a8bf2e7c801e657445ba";
        String movieUrl = "https://api.themoviedb.org/3/movie/" + movieId + "?api_key=" + apiKey;
        String videoUrl = "https://api.themoviedb.org/3/movie/" + movieId + "/videos?api_key=" + apiKey;
        String similarMoviesUrl = "https://api.themoviedb.org/3/movie/" + movieId + "/similar?api_key=" + apiKey;
        String watchProvidersUrl = "https://api.themoviedb.org/3/movie/" + movieId + "/watch/providers?api_key=" + apiKey;

        // Fetch movie details
        java.net.URL url = new java.net.URL(movieUrl);
        java.net.HttpURLConnection conn = (java.net.HttpURLConnection) url.openConnection();
        conn.setRequestMethod("GET");

        java.io.BufferedReader reader = new java.io.BufferedReader(new java.io.InputStreamReader(conn.getInputStream()));
        StringBuilder content = new StringBuilder();
        String inputLine;
        while ((inputLine = reader.readLine()) != null) {
            content.append(inputLine);
        }
        reader.close();

        JSONObject movieDetails = new JSONObject(content.toString());
        String title = movieDetails.getString("title");
        String overview = movieDetails.optString("overview", "No overview available.");
        String posterPath = "https://image.tmdb.org/t/p/w500" + movieDetails.optString("poster_path", "");
        String releaseDate = movieDetails.optString("release_date", "N/A");
        double rating = movieDetails.optDouble("vote_average", 0.0);
        int runtime = movieDetails.optInt("runtime", 0);
        JSONArray genres = movieDetails.getJSONArray("genres");

        // Fetch watch providers
        java.net.URL watchUrl = new java.net.URL(watchProvidersUrl);
        java.net.HttpURLConnection watchConn = (java.net.HttpURLConnection) watchUrl.openConnection();
        watchConn.setRequestMethod("GET");

        java.io.BufferedReader watchReader = new java.io.BufferedReader(new java.io.InputStreamReader(watchConn.getInputStream()));
        StringBuilder watchContent = new StringBuilder();
        while ((inputLine = watchReader.readLine()) != null) {
            watchContent.append(inputLine);
        }
        watchReader.close();

        JSONObject watchProviders = new JSONObject(watchContent.toString());
        JSONObject providers = watchProviders.optJSONObject("results");
        JSONObject indiaProviders = (providers != null) ? providers.optJSONObject("IN") : null;

        // Fetch movie trailers
        java.net.URL videoApiUrl = new java.net.URL(videoUrl);
        java.net.HttpURLConnection videoConn = (java.net.HttpURLConnection) videoApiUrl.openConnection();
        videoConn.setRequestMethod("GET");

        java.io.BufferedReader videoReader = new java.io.BufferedReader(new java.io.InputStreamReader(videoConn.getInputStream()));
        StringBuilder videoContent = new StringBuilder();
        while ((inputLine = videoReader.readLine()) != null) {
            videoContent.append(inputLine);
        }
        videoReader.close();

        JSONObject videoJson = new JSONObject(videoContent.toString());
        JSONArray videos = videoJson.getJSONArray("results");
        String trailerKey = "";
        
        for (int i = 0; i < videos.length(); i++) {
            JSONObject video = videos.getJSONObject(i);
            if ("Trailer".equals(video.optString("type"))) {
                trailerKey = video.getString("key");
                break;
            }
        }

        // Fetch similar movies
        java.net.URL similarUrl = new java.net.URL(similarMoviesUrl);
        java.net.HttpURLConnection similarConn = (java.net.HttpURLConnection) similarUrl.openConnection();
        similarConn.setRequestMethod("GET");

        java.io.BufferedReader similarReader = new java.io.BufferedReader(new java.io.InputStreamReader(similarConn.getInputStream()));
        StringBuilder similarContent = new StringBuilder();
        while ((inputLine = similarReader.readLine()) != null) {
            similarContent.append(inputLine);
        }
        similarReader.close();

        JSONObject similarMoviesJson = new JSONObject(similarContent.toString());
        JSONArray similarMovies = similarMoviesJson.getJSONArray("results");
%>
<!DOCTYPE html>
<html>
<head>
    <title><%= title %></title>
    <link rel="stylesheet" type="text/css" href="css/styles.css">
</head>
<body>
    <div class="container">
        <h2><%= title %></h2>
        <img src="<%= posterPath %>" alt="<%= title %>">
        <p><b>Overview:</b> <%= overview %></p>
        <p><b>Release Date:</b> <%= releaseDate %></p>
        <p><b>Rating:</b> <%= rating %>/10</p>
        <p><b>Runtime:</b> <%= runtime %> mins</p>
        <p><b>Genres:</b> 
            <%
                for (int i = 0; i < genres.length(); i++) {
                    out.print(genres.getJSONObject(i).getString("name"));
                    if (i < genres.length() - 1) out.print(", ");
                }
            %>
        </p>

        <% if (!trailerKey.isEmpty()) { %>
        <h3>Movie Trailer</h3>
        <div class="trailer">
            <iframe width="560" height="315" src="https://www.youtube.com/embed/<%= trailerKey %>" frameborder="0" allowfullscreen></iframe>
        </div>
        <% } %>

        <!-- Streaming Platforms -->
         <!-- Streaming Platforms -->
         
<h3>Watch on</h3>
<div class="streaming-platforms">
    <% if (indiaProviders != null && indiaProviders.has("flatrate")) { 
        JSONArray flatrate = indiaProviders.getJSONArray("flatrate");
        String providerLink = indiaProviders.optString("link", "https://www.google.com/search?q=" + title.replace(" ", "+") + "+watch+online"); // Get TMDB's link
        for (int i = 0; i < flatrate.length(); i++) {
            JSONObject platform = flatrate.getJSONObject(i);
            String providerName = platform.getString("provider_name");
            String logoPath = "https://image.tmdb.org/t/p/w45" + platform.optString("logo_path", "");
    %>
            <div class="platform">
                <img src="<%= logoPath %>" alt="<%= providerName %>">
                <p><%= providerName %></p>
                <a href="<%= providerLink %>" target="_blank">Watch Now</a> <!-- Use TMDB's link -->
            </div>
    <%
        }
    } else {
    %>
        <p>No streaming platforms found for this movie.</p>
    <% } %>
</div>
          
      
     

        <h3>Similar Movies</h3>
        <div class="movie-list">
            <%
                for (int i = 0; i < Math.min(similarMovies.length(), 6); i++) {
                    JSONObject similarMovie = similarMovies.getJSONObject(i);
                    int similarMovieId = similarMovie.getInt("id");
                    String similarTitle = similarMovie.getString("title");
                    String similarPosterPath = "https://image.tmdb.org/t/p/w500" + similarMovie.optString("poster_path", "");
            %>
                    <div class="movie">
                        <img src="<%= similarPosterPath %>" alt="<%= similarTitle %>">
                        <p><%= similarTitle %></p>
                        <a href="movieDetails.jsp?id=<%= similarMovieId %>">View Details</a>
                    </div>
            <%
                }
            %>
        </div>

        <a href="FetchMoviesServlet">Back to Dashboard</a>
    </div>
</body>
</html>
<%
    } catch (Exception e) {
%>
    <p>Error fetching movie details. Please try again.</p>
    <a href="dashboard.jsp">Back to Dashboard</a>
<%
    }
%>
