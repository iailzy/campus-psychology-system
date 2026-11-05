package com.campus.service;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class AssessmentCatalogTest {
    @Test
    void phq9CalculatesScoreAndRisk() {
        int[] answers = {2, 2, 1, 2, 1, 2, 1, 0, 0};
        AssessmentCatalog.Evaluation result = AssessmentCatalog.evaluate("PHQ9", answers);

        assertEquals(11, result.score());
        assertEquals("MODERATE", result.riskLevel());
        assertFalse(result.needsFollowUp());
    }

    @Test
    void phq9SelfHarmAnswerForcesHighRisk() {
        int[] answers = {0, 0, 0, 0, 0, 0, 0, 0, 1};
        AssessmentCatalog.Evaluation result = AssessmentCatalog.evaluate("PHQ9", answers);

        assertEquals(1, result.score());
        assertEquals("SEVERE", result.riskLevel());
        assertTrue(result.needsFollowUp());
    }

    @Test
    void gad7CalculatesSeverity() {
        int[] answers = {3, 3, 2, 2, 2, 2, 1};
        AssessmentCatalog.Evaluation result = AssessmentCatalog.evaluate("GAD7", answers);

        assertEquals(15, result.score());
        assertEquals("SEVERE", result.riskLevel());
        assertFalse(result.needsFollowUp());
    }

    @Test
    void rejectsIncompleteAnswers() {
        assertThrows(IllegalArgumentException.class,
                () -> AssessmentCatalog.evaluate("PHQ9", new int[]{0, 1}));
    }
}
