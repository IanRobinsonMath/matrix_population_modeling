% plot adult lionfish and adult predator asymptotics vs. alpha
% bifurcations for beta =0.9, agility =0.5, K=1e12, Tmax = 1e6. Values of
% alpha in the neighborhoods of .78 and 1.3 give interesting results.

clear; clc;

% --- Fixed parameters ---
beta = 0.9;
agility = 0.5;
K = 1e12;
Tmax = 1e6; %change if you want to run the model for longer.
% Keep in mind more time isn't always better and will cause this to run
% slower. To find when the asymptotic behavior kicks in, you may want to
% use our original code to find out the time value at which the population
% starts bouncing back and forth between only a couple of values. Making
% Tmax maybe only one (or two to be safe) orders of magnitude bigger than this value is
% all you should need.
t_min = Tmax - 1000;   % will plot last 1000 population configurations

% --- Alpha values ---
alpha_vals = linspace(0, 2, 50); 
%linspace(starting alpha value, ending alpha value, number of alpha values to sample between the two)
num_alphas = length(alpha_vals);

% Length of the stored time history for each alpha
segment_len = Tmax - t_min + 1;

% ============================================================
% PREALLOCATE ARRAYS
% ============================================================
lionfish_all   = zeros(segment_len, num_alphas);
predator_all   = zeros(segment_len, num_alphas);
alpha_expanded = zeros(segment_len, num_alphas);
% (We will reshape these later for the orbit plots)
% ============================================================

% Loop through alpha values
for i = 1:num_alphas
    alpha = alpha_vals(i);
    fprintf('Running simulation for alpha = %.3f\n', alpha);

    % Run simulation
    [adult_lionfish_pop, adult_predator_pop] = pop_phase_space_data( ...
        alpha, beta, agility, K, Tmax, t_min);

    % Extract relevant range
    lionfish_range = adult_lionfish_pop(t_min:end);
    predator_range = adult_predator_pop(t_min:end);

    % Store directly in preallocated matrices
    lionfish_all(:, i)   = lionfish_range(:);
    predator_all(:, i)   = predator_range(:);
    alpha_expanded(:, i) = alpha;   % expands automatically
end

% Reshape for orbit diagrams
lionfish_flat   = lionfish_all(:);
predator_flat   = predator_all(:);
alpha_flat      = alpha_expanded(:);

% --- Plot: Adult Lionfish vs Alpha ---
figure;
scatter(alpha_flat, lionfish_flat, 5, 'r', 'filled');
xlabel('\alpha');
ylabel('Adult Lionfish Population');
title('Adult Lionfish Population vs. \alpha');
grid on;

% --- Plot: Adult Predator vs Alpha ---
figure;
scatter(alpha_flat, predator_flat, 5, 'b', 'filled');
xlabel('\alpha');
ylabel('Adult Predator Population');
title('Adult Predator Population vs. \alpha');
grid on;