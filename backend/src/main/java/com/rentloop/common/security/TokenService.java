package com.rentloop.common.security;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.Base64;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class TokenService {
    public static final long ACCESS_TOKEN_SECONDS = 900;

    private static final String HEADER_JSON =
            "{\"alg\":\"HS256\",\"typ\":\"JWT\"}";

    private static final Pattern SUBJECT_PATTERN =
            Pattern.compile("\"sub\"\\s*:\\s*\"([0-9]+)\"");

    private static final Pattern EXPIRY_PATTERN =
            Pattern.compile("\"exp\"\\s*:\\s*([0-9]+)");

    private final byte[] secret;
    private final SecureRandom secureRandom = new SecureRandom();

    public TokenService(
            @Value("${rentloop.security.jwt-secret}") String secret) {
        this.secret = secret.getBytes(StandardCharsets.UTF_8);

        if (this.secret.length < 32) {
            throw new IllegalStateException(
                    "JWT_SECRET en az 32 byte olmalıdır.");
        }
    }

    public String createAccessToken(long userId) {
        try {
            String header =
                    encode(HEADER_JSON.getBytes(StandardCharsets.UTF_8));

            long now = Instant.now().getEpochSecond();

            String payloadJson = "{\"sub\":\"" + userId + "\","
                    + "\"iat\":" + now + ","
                    + "\"exp\":" + (now + ACCESS_TOKEN_SECONDS) + ","
                    + "\"jti\":\"" + randomUrlToken(16) + "\"}";

            String payload =
                    encode(payloadJson.getBytes(StandardCharsets.UTF_8));

            String signingInput = header + "." + payload;

            return signingInput + "." + encode(hmac(signingInput));
        } catch (Exception ex) {
            throw new IllegalStateException(
                    "Access token üretilemedi.", ex);
        }
    }

    public long parseUserId(String token) {
        try {
            String[] parts = token.split("\\.");

            if (parts.length != 3) {
                throw new IllegalArgumentException();
            }

            String expectedHeader =
                    encode(HEADER_JSON.getBytes(StandardCharsets.UTF_8));

            if (!expectedHeader.equals(parts[0])) {
                throw new IllegalArgumentException();
            }

            String signingInput = parts[0] + "." + parts[1];
            byte[] expectedSignature = hmac(signingInput);
            byte[] actualSignature =
                    Base64.getUrlDecoder().decode(parts[2]);

            if (!MessageDigest.isEqual(expectedSignature, actualSignature)) {
                throw new IllegalArgumentException();
            }

            String payload = new String(
                    Base64.getUrlDecoder().decode(parts[1]),
                    StandardCharsets.UTF_8);

            Matcher subjectMatcher = SUBJECT_PATTERN.matcher(payload);
            Matcher expiryMatcher = EXPIRY_PATTERN.matcher(payload);

            if (!subjectMatcher.find() || !expiryMatcher.find()) {
                throw new IllegalArgumentException();
            }

            long userId = Long.parseLong(subjectMatcher.group(1));
            long expiry = Long.parseLong(expiryMatcher.group(1));

            if (expiry <= Instant.now().getEpochSecond()) {
                throw new IllegalArgumentException();
            }

            return userId;
        } catch (Exception ex) {
            throw new IllegalArgumentException(
                    "Geçersiz veya süresi dolmuş access token.");
        }
    }

    public String newRefreshToken() {
        return randomUrlToken(48);
    }

    public String hashRefreshToken(String token) {
        try {
            byte[] hash = MessageDigest.getInstance("SHA-256")
                    .digest(token.getBytes(StandardCharsets.UTF_8));

            return java.util.HexFormat.of().formatHex(hash);
        } catch (Exception ex) {
            throw new IllegalStateException(
                    "Refresh token özetlenemedi.", ex);
        }
    }

    private byte[] hmac(String input) throws Exception {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(secret, "HmacSHA256"));

        return mac.doFinal(input.getBytes(StandardCharsets.US_ASCII));
    }

    private String randomUrlToken(int byteCount) {
        byte[] value = new byte[byteCount];
        secureRandom.nextBytes(value);

        return Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString(value);
    }

    private String encode(byte[] value) {
        return Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString(value);
    }
}