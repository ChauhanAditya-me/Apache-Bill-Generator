package com.example;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.text.DecimalFormat;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "ElectricityBillServlet", urlPatterns = {"/calculate"})
public class ElectricityBillServlet extends HttpServlet {

    private static final DecimalFormat CURRENCY_FORMAT = new DecimalFormat("0.00");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int defaultUnits = 180;
        setBillState(request, defaultUnits, "Read your meter. Know your bill.");
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String unitsParam = request.getParameter("units");
        String resultMessage;
        String previousUnits = unitsParam != null ? unitsParam : "";

        try {
            int units = Integer.parseInt(unitsParam.trim());
            if (units < 0) {
                throw new NumberFormatException("Negative units are not allowed");
            }

            resultMessage = String.format("Total units: %d, Electricity bill: Rs. %s", units,
                    CURRENCY_FORMAT.format(calculateBill(units)));
            setBillState(request, units, resultMessage);
            request.setAttribute("previousUnits", previousUnits);
        } catch (NumberFormatException ex) {
            resultMessage = "Please enter a valid non-negative number of units.";
            request.setAttribute("resultMessage", resultMessage);
            request.setAttribute("previousUnits", previousUnits);
            request.setAttribute("unitsValue", 0);
            request.setAttribute("totalAmount", "0.00");
            request.setAttribute("breakdown", new ArrayList<String>());
        }

        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }

    private void setBillState(HttpServletRequest request, int units, String resultMessage) {
        double billAmount = calculateBill(units);
        List<String> breakdown = buildBreakdown(units);

        request.setAttribute("resultMessage", resultMessage);
        request.setAttribute("previousUnits", String.valueOf(units));
        request.setAttribute("breakdown", breakdown);
        request.setAttribute("totalAmount", CURRENCY_FORMAT.format(billAmount));
        request.setAttribute("unitsValue", units);
    }

    private List<String> buildBreakdown(int units) {
        List<String> breakdown = new ArrayList<>();
        int remaining = units;
        int slabUnits;
        double cost;

        slabUnits = Math.min(remaining, 50);
        if (slabUnits > 0) {
            cost = slabUnits * 3.50;
            breakdown.add(String.format("First %d unit(s) @ Rs. 3.50 = Rs. %s", slabUnits, CURRENCY_FORMAT.format(cost)));
            remaining -= slabUnits;
        }

        slabUnits = Math.min(remaining, 100);
        if (slabUnits > 0) {
            cost = slabUnits * 4.00;
            breakdown.add(String.format("Next %d unit(s) @ Rs. 4.00 = Rs. %s", slabUnits, CURRENCY_FORMAT.format(cost)));
            remaining -= slabUnits;
        }

        slabUnits = Math.min(remaining, 100);
        if (slabUnits > 0) {
            cost = slabUnits * 5.20;
            breakdown.add(String.format("Next %d unit(s) @ Rs. 5.20 = Rs. %s", slabUnits, CURRENCY_FORMAT.format(cost)));
            remaining -= slabUnits;
        }

        if (remaining > 0) {
            cost = remaining * 6.50;
            breakdown.add(String.format("Above 250: %d unit(s) @ Rs. 6.50 = Rs. %s", remaining, CURRENCY_FORMAT.format(cost)));
        }

        return breakdown;
    }

    private double calculateBill(int units) {
        double bill = 0.0;

        if (units <= 50) {
            bill = units * 3.50;
        } else if (units <= 150) {
            bill = 50 * 3.50 + (units - 50) * 4.00;
        } else if (units <= 250) {
            bill = 50 * 3.50 + 100 * 4.00 + (units - 150) * 5.20;
        } else {
            bill = 50 * 3.50 + 100 * 4.00 + 100 * 5.20 + (units - 250) * 6.50;
        }

        return bill;
    }
}
