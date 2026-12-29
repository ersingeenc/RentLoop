package com.rentloop.auth.service;

import com.rentloop.auth.dto.AuthDtos.AuthResponse;
import com.rentloop.auth.dto.AuthDtos.LoginRequest;
import com.rentloop.auth.dto.AuthDtos.RegisterRequest;
import com.rentloop.auth.dto.AuthDtos.UserSummary;
import com.rentloop.auth.repository.AuthRepository;
import com.rentloop.common.error.AuthException;
import com.rentloop.common.security.TokenService;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Locale;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthService {
    private static final long REFRESH_TOKEN_DAYS = 7;

    private final AuthRepository authRepository;
    private final PasswordEncoder passwordEncoder;
    private final TokenService tokenService;

    public AuthService(AuthRepository authRepository,
                       PasswordEncoder passwordEncoder,
                       TokenService tokenService) {
        this.authRepository = authRepository;
        this.passwordEncoder = passwordEncoder;
        this.tokenService = tokenService;
    }

    @Transactional
    public UserSummary register(RegisterRequest request) {
        String email = normalizeEmail(request.email());
        String fullName = request.fullName().trim();
        ensurePasswordSize(request.password());

        if (fullName.isBlank()) {
            throw new AuthException(HttpStatus.BAD_REQUEST,
                    "VALIDATION_ERROR", "Ad soyad boş olamaz.");
        }

        if (authRepository.existsByEmail(email)) {
            throw new AuthException(HttpStatus.CONFLICT,
                    "EMAIL_ALREADY_EXISTS",
                    "Bu e-posta adresi kullanılıyor.");
        }

        long userId = authRepository.createUser(
                email,
                passwordEncoder.encode(request.password()),
                fullName);

        long roleId = authRepository.findRoleId("KIRACI");
        authRepository.assignRole(userId, roleId);

        return authRepository.findUserSummary(userId);
    }

    @Transactional
    public AuthResponse login(LoginRequest request) {
        String email = normalizeEmail(request.email());
        AuthRepository.LoginUser user =
                authRepository.findLoginUserByEmail(email);

        if (user == null
                || !"ACTIVE".equals(user.status())
                || !passwordEncoder.matches(
                request.password(), user.passwordHash())) {
            throw invalidCredentials();
        }

        return issueAuthResponse(user.id());
    }

    @Transactional
    public AuthResponse refresh(String rawToken) {
        String hash = tokenService.hashRefreshToken(rawToken);

        AuthRepository.RefreshToken token =
                authRepository.findRefreshTokenForUpdate(hash);

        if (token == null || token.revoked() || !token.notExpired()) {
            throw invalidRefresh();
        }

        if (!"ACTIVE".equals(
                authRepository.findUserStatus(token.userId()))) {
            throw invalidRefresh();
        }

        authRepository.revokeRefreshToken(token.id());
        return issueAuthResponse(token.userId());
    }

    @Transactional
    public void logout(String rawToken) {
        authRepository.revokeRefreshTokenByHash(
                tokenService.hashRefreshToken(rawToken));
    }

    private AuthResponse issueAuthResponse(long userId) {
        String refreshToken = tokenService.newRefreshToken();

        authRepository.createRefreshToken(
                userId,
                tokenService.hashRefreshToken(refreshToken),
                Timestamp.from(
                        Instant.now().plus(REFRESH_TOKEN_DAYS, ChronoUnit.DAYS)));

        UserSummary user = authRepository.findUserSummary(userId);

        return new AuthResponse(
                tokenService.createAccessToken(userId),
                refreshToken,
                TokenService.ACCESS_TOKEN_SECONDS,
                user);
    }

    private String normalizeEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }

    private void ensurePasswordSize(String password) {
        if (password.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new AuthException(HttpStatus.BAD_REQUEST,
                    "VALIDATION_ERROR",
                    "Parola UTF-8 olarak en fazla 72 byte olabilir.");
        }
    }

    private AuthException invalidCredentials() {
        return new AuthException(HttpStatus.UNAUTHORIZED,
                "INVALID_CREDENTIALS",
                "E-posta veya parola hatalı.");
    }

    private AuthException invalidRefresh() {
        return new AuthException(HttpStatus.UNAUTHORIZED,
                "INVALID_REFRESH_TOKEN",
                "Oturum geçersiz veya süresi dolmuş.");
    }
}