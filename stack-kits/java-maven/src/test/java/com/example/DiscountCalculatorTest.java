package com.example;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class DiscountCalculatorTest {

    @Test
    @DisplayName("HLD-3.1: applies 10% discount when amount is above $100")
    void appliesTenPercentDiscountAboveThreshold() {
        DiscountCalculator calculator = new DiscountCalculator();
        assertThat(calculator.calculateTotal(120.00)).isEqualTo(108.00);
    }

    @Test
    @DisplayName("HLD-3.2: applies no discount when amount is $100 or below")
    void appliesNoDiscountAtOrBelowThreshold() {
        DiscountCalculator calculator = new DiscountCalculator();
        assertThat(calculator.calculateTotal(80.00)).isEqualTo(80.00);
    }
}
