<%@ page import="org.json.*" %>
<%
    String moviesJson = request.getParameter("moviesJson");
    if (moviesJson != null) {
        try {
            JSONObject jsonObj = new JSONObject(moviesJson);
            JSONArray movies = jsonObj.getJSONArray("results");

            for (int i = 0; i < movies.length(); i++) {
                JSONObject movie = movies.getJSONObject(i);
                int movieId = movie.getInt("id");
                String title = movie.getString("title");
                String posterPath = "https://image.tmdb.org/t/p/w500" + movie.optString("poster_path", "");
%>
                <div class="movie">
                    <img src="<%= posterPath %>" alt="<%= title %>">
                    <p><%= title %></p>
                    <a href="movieDetails.jsp?id=<%= movieId %>">View Details</a>
                </div>
<%
            }
        } catch (JSONException e) {
%>
            <p>Error loading movies. Please try again.</p>
<%
        }
    } else {
%>
    <p>No movies available at the moment.</p>
<%
    }
%>
