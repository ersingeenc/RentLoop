package com.rentloop.common.config;

import com.rentloop.common.security.AccessTokenFilter;
import com.rentloop.common.security.TokenService;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
public class SecurityConfig {
    @Bean
    AccessTokenFilter accessTokenFilter(TokenService tokenService,
                                        JdbcTemplate jdbcTemplate) {
        return new AccessTokenFilter(tokenService, jdbcTemplate);
    }

    @Bean
    SecurityFilterChain securityFilterChain(HttpSecurity http,
                                            AccessTokenFilter accessTokenFilter)
            throws Exception {
        return http
                .csrf(csrf -> csrf.disable())
                .httpBasic(basic -> basic.disable())
                .formLogin(form -> form.disable())
                .sessionManagement(session ->
                        session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .exceptionHandling(errors -> errors
                        .authenticationEntryPoint((req, res, ex) -> res.setStatus(401))
                        .accessDeniedHandler((req, res, ex) -> res.setStatus(403)))
                .authorizeHttpRequests(authorize -> authorize
                        .requestMatchers(
                                "/actuator/health",
                                "/api/v1/auth/register",
                                "/api/v1/auth/login",
                                "/api/v1/auth/refresh",
                                "/api/v1/auth/logout"
                        ).permitAll()
                        .requestMatchers(HttpMethod.GET,
                                "/api/v1/categories",
                                "/api/v1/products",
                                "/api/v1/products/**")
                        .hasAuthority("PERM_CATALOG_READ")
                        .requestMatchers(HttpMethod.POST, "/api/v1/owner/products")
                        .hasAnyAuthority("PERM_PRODUCT_OWN_WRITE", "PERM_OWNER_ACTIVATE")
                        .requestMatchers(HttpMethod.GET, "/api/v1/owner/products")
                        .hasAnyAuthority("PERM_PRODUCT_OWN_WRITE", "PERM_OWNER_ACTIVATE")
                        .requestMatchers("/api/v1/me/favorites", "/api/v1/me/favorites/**")
                        .hasAuthority("PERM_FAVORITE_SELF")
                        .requestMatchers(HttpMethod.POST, "/api/v1/reservations")
                        .hasAuthority("PERM_RESERVATION_CREATE")
                        .requestMatchers(HttpMethod.GET, "/api/v1/me/reservations")
                        .hasAuthority("PERM_RESERVATION_PARTY_READ")
                        .requestMatchers(HttpMethod.GET, "/api/v1/owner/reservations")
                        .hasAuthority("PERM_RESERVATION_DECIDE")
                        .requestMatchers(HttpMethod.POST,
                                "/api/v1/reservations/*/approve", "/api/v1/reservations/*/reject")
                        .hasAuthority("PERM_RESERVATION_DECIDE")
                        .requestMatchers("/api/v1/me").hasAuthority("PERM_PROFILE_SELF")
                        .requestMatchers("/api/v1/me/addresses", "/api/v1/me/addresses/*")
                        .hasAuthority("PERM_ADDRESS_SELF")
                        .requestMatchers("/api/v1/me/notifications", "/api/v1/me/notifications/*/read")
                        .hasAuthority("PERM_NOTIFICATION_SELF")
                        .requestMatchers(HttpMethod.GET, "/api/v1/reservations/*")
                        .hasAuthority("PERM_RESERVATION_PARTY_READ")
                        .requestMatchers(HttpMethod.POST, "/api/v1/reservations/*/cancel")
                        .hasAuthority("PERM_RESERVATION_CANCEL")
                        .requestMatchers("/api/v1/owner/products/*/blocks",
                                "/api/v1/owner/products/*/blocks/*")
                        .hasAuthority("PERM_PRODUCT_OWN_WRITE")
                        .requestMatchers("/api/v1/admin/categories", "/api/v1/admin/categories/*")
                        .hasAuthority("PERM_CATEGORY_ADMIN")
                        .requestMatchers("/api/v1/admin/users").hasAuthority("PERM_USER_ADMIN")
                        .requestMatchers("/api/v1/admin/users/*/roles").hasAuthority("PERM_ROLE_ADMIN")
                        .requestMatchers("/api/v1/**").denyAll()
                        .anyRequest().authenticated())
                .addFilterBefore(accessTokenFilter,
                        UsernamePasswordAuthenticationFilter.class)
                .build();
    }

    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
