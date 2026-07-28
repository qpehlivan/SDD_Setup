package com.example;

public class DiscountCalculator {

    private static final double DISCOUNT_THRESHOLD = 100.0;
    private static final double DISCOUNT_RATE = 0.10;

    public double calculateTotal(double amount) {
        if (amount > DISCOUNT_THRESHOLD) {
            return amount * (1 - DISCOUNT_RATE);
        }
        return amount;
    }
}
