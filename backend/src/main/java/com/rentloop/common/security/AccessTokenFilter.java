package com.rentloop.common.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

public class AccessTokenFilter extends OncePerRequestFilter {
    private final TokenService tokenService;
    private final JdbcTemplate jdbcTemplate;

    public AccessTokenFilter(TokenService tokenService, JdbcTemplate jdbcTemplate) {
        this.tokenService = tokenService;
        this.jdbcTemplate = jdbcTemplate;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain)
            throws ServletException, IOException {
        String header = request.getHeader("Authorization");

        if (header != null && header.startsWith("Bearer ")) {
            try {
                long userId = tokenService.parseUserId(header.substring(7));

                String status = jdbcTemplate.queryForObject(
                        "SELECT status FROM users WHERE id = ?",
                        String.class,
                        userId);

                if ("ACTIVE".equals(status)) {
                    List<SimpleGrantedAuthority> authorities = jdbcTemplate.query(
                            "SELECT DISTINCT p.code FROM permissions p " +
                                    "JOIN role_permissions rp ON rp.permission_id = p.id " +
                                    "JOIN user_roles ur ON ur.role_id = rp.role_id " +
                                    "WHERE ur.user_id = ?",
                            (rs, rowNum) -> new SimpleGrantedAuthority(
                                    "PERM_" + rs.getString(1)),
                            userId);

                    var authentication =
                            new UsernamePasswordAuthenticationToken(
                                    Long.toString(userId), null, authorities);

                    SecurityContextHolder.getContext()
                            .setAuthentication(authentication);
                }
            } catch (Exception ignored) {
                SecurityContextHolder.clearContext();
            }
        }

        filterChain.doFilter(request, response);
    }
}