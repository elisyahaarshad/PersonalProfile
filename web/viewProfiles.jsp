<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.*"%>
<%@page import="com.profile.ProfileBean"%>

<%
    // Store all profiles
    List<ProfileBean> profiles = new ArrayList<ProfileBean>();

    // Get search keyword
    String search = request.getParameter("search");

    if (search == null) {
        search = "";
    }

    // Database connection details
    String dbURL = "jdbc:derby://localhost:1527/student_profiles";
    String dbUser = "app";
    String dbPassword = "app";

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        // Load Derby JDBC Driver
        Class.forName("org.apache.derby.jdbc.ClientDriver");

        // Connect to database
        conn = DriverManager.getConnection(
            dbURL, dbUser, dbPassword
        );

        // SQL query
        String sql;

        if (search.trim().isEmpty()) {
            sql = "SELECT * FROM profiles";
        } else {
            sql = "SELECT * FROM profiles "
                + "WHERE LOWER(name) LIKE LOWER(?) "
                + "OR student_id LIKE ?";
        }

        ps = conn.prepareStatement(sql);

        // Set search values
        if (!search.trim().isEmpty()) {
            ps.setString(1, "%" + search.trim() + "%");
            ps.setString(2, "%" + search.trim() + "%");
        }

        // Execute query
        rs = ps.executeQuery();

        // Retrieve database records
        while (rs.next()) {

            ProfileBean profile = new ProfileBean();

            profile.setId(rs.getInt("id"));
            profile.setName(rs.getString("name"));
            profile.setStudentId(rs.getString("student_id"));
            profile.setProgramme(rs.getString("programme"));
            profile.setEmail(rs.getString("email"));
            profile.setHobbies(rs.getString("hobbies"));
            profile.setIntroduction(rs.getString("introduction"));

            profiles.add(profile);
        }

    } catch (Exception e) {

        request.setAttribute("errorMessage", e.getMessage());

    } finally {

        // Close database resources
        try {
            if (rs != null) {
                rs.close();
            }

            if (ps != null) {
                ps.close();
            }

            if (conn != null) {
                conn.close();
            }

        } catch (SQLException e) {
            // Database closing error
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>View All Profiles</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f5f2fa;
            color: #333;
            margin: 0;
            padding: 40px 20px;
        }

        .container {
            max-width: 850px;
            margin: auto;
            background: white;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.08);
        }

        h2 {
            text-align: center;
            color: #6846a5;
        }

        .subtitle {
            text-align: center;
            font-size: 13px;
            color: #777;
            margin-bottom: 25px;
        }

        .search-form {
            display: flex;
            gap: 10px;
            margin-bottom: 25px;
        }

        .search-form input {
            flex: 1;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 6px;
            font-size: 14px;
        }

        .search-form button {
            background: #6846a5;
            color: white;
            border: none;
            padding: 12px 20px;
            border-radius: 6px;
            cursor: pointer;
        }

        .search-form button:hover {
            background: #55368d;
        }

        .profile-card {
            background: #faf8fd;
            border: 1px solid #e9e1f3;
            border-radius: 8px;
            padding: 18px;
            margin-bottom: 15px;
        }

        .profile-card p {
            margin: 9px 0;
            font-size: 14px;
        }

        .profile-card strong {
            color: #6846a5;
        }

        .button {
            display: block;
            text-align: center;
            background: #6846a5;
            color: white;
            text-decoration: none;
            padding: 12px;
            border-radius: 6px;
            margin-top: 20px;
        }

        .button:hover {
            background: #55368d;
        }

        .empty {
            text-align: center;
            color: #777;
            padding: 25px;
        }

        .clear-search {
            text-align: center;
            margin-bottom: 20px;
            font-size: 13px;
        }

        .clear-search a {
            color: #6846a5;
        }

        .error {
            background: #fff0f0;
            color: #b00020;
            padding: 12px;
            border-radius: 6px;
            margin-bottom: 15px;
        }
    </style>
</head>

<body>

<div class="container">

    <h2>All Student Profiles</h2>

    <p class="subtitle">
        View and search all profiles saved in the database
    </p>

    <% if (request.getAttribute("errorMessage") != null) { %>

        <div class="error">
            Database Error:
            <%= request.getAttribute("errorMessage") %>
        </div>

    <% } %>

    <!-- Search Form -->
    <form action="viewProfiles.jsp" method="get"
          class="search-form">

        <input type="text"
               name="search"
               placeholder="Search by name or student ID..."
               value="<%= search %>">

        <button type="submit">Search</button>

    </form>

    <!-- Clear Search -->
    <% if (!search.trim().isEmpty()) { %>

        <div class="clear-search">
            <a href="viewProfiles.jsp">
                Clear Search / View All
            </a>
        </div>

    <% } %>

    <!-- Display Profiles -->
    <% if (profiles.isEmpty()) { %>

        <p class="empty">No profiles found.</p>

    <% } else { %>

        <% for (ProfileBean p : profiles) { %>

            <div class="profile-card">

                <p><strong>Profile ID:</strong>
                    <%= p.getId() %>
                </p>

                <p><strong>Name:</strong>
                    <%= p.getName() %>
                </p>

                <p><strong>Student ID:</strong>
                    <%= p.getStudentId() %>
                </p>

                <p><strong>Programme:</strong>
                    <%= p.getProgramme() %>
                </p>

                <p><strong>Email:</strong>
                    <%= p.getEmail() %>
                </p>

                <p><strong>Hobbies:</strong>
                    <%= p.getHobbies() %>
                </p>

                <p><strong>Introduction:</strong>
                    <%= p.getIntroduction() %>
                </p>

            </div>

        <% } %>

    <% } %>

    <a href="index.html" class="button">
        Back to Profile Form
    </a>

</div>

</body>
</html>
