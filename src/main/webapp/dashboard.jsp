<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.io.*, java.net.*, org.json.*, jakarta.servlet.http.*, jakarta.servlet.*" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String moviesJson = (String) request.getAttribute("movies");
    String trendingMoviesJson = (String) request.getAttribute("trendingMovies");
    String bollywoodMoviesJson = (String) request.getAttribute("bollywoodMovies");
    String marathiMoviesJson = (String) request.getAttribute("marathiMovies");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Dashboard</title>
    <link rel="stylesheet" type="text/css" href="css/styles.css">
</head>
<body>
    <div class="container">
        <h2>Welcome, <%= session.getAttribute("user") %>!</h2>
        <a href="LogoutServlet" class="logout-btn">Logout</a>

        <!-- Movie Search Feature -->
        <form action="SearchMoviesServlet" method="GET">
            <input type="text" name="query" placeholder="Search for movies..." required>
            <button type="submit">Search</button>
        </form>

        <!-- Genre Selection Feature -->
        <form action="GenreMoviesServlet" method="GET">
            <label>Select Genre:</label>
            <select name="genreId">
                <option value="28">Action</option>
                <option value="35">Comedy</option>
                <option value="18">Drama</option>
                <option value="27">Horror</option>
                <option value="878">Sci-Fi</option>
                <option value="53">Thriller</option>
            </select>
            <button type="submit">Show Movies</button>
        </form>

        <!-- Popular Movies Section -->
        <h3>Popular Movies</h3>
        <div class="movie-list">
            <jsp:include page="moviesList.jsp">
                <jsp:param name="moviesJson" value="<%= moviesJson %>" />
            </jsp:include>
        </div>

        <!-- Trending Movies Section -->
        <h3>Trending Movies</h3>
        <div class="movie-list">
            <jsp:include page="moviesList.jsp">
                <jsp:param name="moviesJson" value="<%= trendingMoviesJson %>" />
            </jsp:include>
        </div>

        <!-- Bollywood Movies Section -->
        <h3>Bollywood Movies</h3>
        <div class="movie-list">
            <jsp:include page="moviesList.jsp">
                <jsp:param name="moviesJson" value="<%= bollywoodMoviesJson %>" />
            </jsp:include>
        </div>

        <!-- Marathi Movies Section -->
        <h3>Marathi Movies</h3>
        <div class="movie-list">
            <jsp:include page="moviesList.jsp">
                <jsp:param name="moviesJson" value="<%= marathiMoviesJson %>" />
            </jsp:include>
        </div>
    </div>
</body>
</html>
