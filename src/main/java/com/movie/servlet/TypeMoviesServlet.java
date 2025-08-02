package com.movie.servlet;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.HashMap;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

//@WebServlet("/TypeMoviesServlet")
public class TypeMoviesServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String API_KEY = "bc9d6c9e05d6a8bf2e7c801e657445ba";
    
    private static final Map<String, String> TYPE_MAP = new HashMap<>();
    
    static {
        TYPE_MAP.put("bollywood", "8839"); // TMDB Collection or Genre ID for Bollywood
        TYPE_MAP.put("hollywood", "9648"); // Example Hollywood Genre ID
        TYPE_MAP.put("series", "10770"); // TV Series Genre ID
        TYPE_MAP.put("south", "8816"); // South Indian Movies Genre ID
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String type = request.getParameter("type");
        String genreId = TYPE_MAP.getOrDefault(type, "");
        
        if (genreId.isEmpty()) {
            request.setAttribute("typeMovies", null);
            request.getRequestDispatcher("typeMovies.jsp").forward(request, response);
            return;
        }

        String apiUrl = "https://api.themoviedb.org/3/discover/movie?api_key=" + API_KEY + "&with_genres=" + genreId;
        
        try {
            URL url = new URL(apiUrl);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            
            InputStream inputStream = conn.getInputStream();
            String jsonResponse = new String(inputStream.readAllBytes());
            inputStream.close();
            
            request.setAttribute("typeMovies", jsonResponse);
        } catch (IOException e) {
            request.setAttribute("typeMovies", null);
        }
        
        request.getRequestDispatcher("typeMovies.jsp").forward(request, response);
    }
}
