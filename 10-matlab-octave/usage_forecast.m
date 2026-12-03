% usage_forecast.m - MATLAB/Octave compatible
% Forecast weekly lab equipment checkouts with linear regression.
set(0, "defaultfigurevisible", "off");

weeks     = (1:10)';
checkouts = [12 15 14 18 21 20 24 27 26 30]';

% Linear regression: checkouts = a*week + b
p    = polyfit(weeks, checkouts, 1);
fit  = polyval(p, weeks);
next = polyval(p, 11:13);

% R^2 goodness of fit
ss_res = sum((checkouts - fit).^2);
ss_tot = sum((checkouts - mean(checkouts)).^2);
r2     = 1 - ss_res / ss_tot;

printf("Slope: %.2f checkouts/week\n", p(1));
printf("R^2:   %.3f\n", r2);
printf("Forecast weeks 11-13: %s\n", mat2str(round(next)));

% Matrix example: solve a 3x3 linear system A*x = b
A = [4 -2 1; -2 4 -2; 1 -2 4];
b = [11; -16; 17];
x = A \ b;
printf("Solution to A*x=b: %s\n", mat2str(x', 4));

% Plot
plot(weeks, checkouts, "o", weeks, fit, "-", 11:13, next, "x--");
xlabel("Week"); ylabel("Checkouts");
title(sprintf("Lab Checkout Forecast (R^2 = %.3f)", r2));
legend("Actual", "Linear fit", "Forecast", "location", "northwest");
grid on;
print("-dpng", "forecast.png");
printf("Saved forecast.png\n");
