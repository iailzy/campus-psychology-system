package com.campus.service;

import java.time.Duration;
import java.util.concurrent.ConcurrentHashMap;

public class LoginAttemptService {
    private static final int MAX_ATTEMPTS = 5;
    private static final long WINDOW_MILLIS = Duration.ofMinutes(10).toMillis();
    private static final long LOCK_MILLIS = Duration.ofMinutes(10).toMillis();
    private static final ConcurrentHashMap<String, Attempt> ATTEMPTS = new ConcurrentHashMap<>();

    public boolean isBlocked(String key) {
        Attempt attempt = ATTEMPTS.get(key);
        if (attempt == null) {
            return false;
        }
        synchronized (attempt) {
            long now = System.currentTimeMillis();
            if (attempt.blockedUntil > now) {
                return true;
            }
            if (attempt.blockedUntil > 0 || now - attempt.firstAttempt > WINDOW_MILLIS) {
                ATTEMPTS.remove(key, attempt);
            }
            return false;
        }
    }

    public void recordFailure(String key) {
        long now = System.currentTimeMillis();
        if (ATTEMPTS.size() > 1_000) {
            ATTEMPTS.entrySet().removeIf(entry -> isExpired(entry.getValue(), now));
        }
        Attempt attempt = ATTEMPTS.computeIfAbsent(key, ignored -> new Attempt(now));
        synchronized (attempt) {
            if (now - attempt.firstAttempt > WINDOW_MILLIS) {
                attempt.firstAttempt = now;
                attempt.count = 0;
                attempt.blockedUntil = 0;
            }
            attempt.count += 1;
            if (attempt.count >= MAX_ATTEMPTS) {
                attempt.blockedUntil = now + LOCK_MILLIS;
            }
        }
    }

    public void reset(String key) {
        ATTEMPTS.remove(key);
    }

    private boolean isExpired(Attempt attempt, long now) {
        synchronized (attempt) {
            return (attempt.blockedUntil == 0 && now - attempt.firstAttempt > WINDOW_MILLIS)
                    || (attempt.blockedUntil > 0 && attempt.blockedUntil <= now);
        }
    }

    private static final class Attempt {
        private long firstAttempt;
        private int count;
        private long blockedUntil;

        private Attempt(long firstAttempt) {
            this.firstAttempt = firstAttempt;
        }
    }
}
