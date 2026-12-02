function [adult_lionfish_pop, adult_predator_pop] = pop_phase_space_data(alpha, beta, agility, K, Tmax, t_min)
    % Lionfish and predator population simulation
    % Returns adult lionfish and predator populations over time

    % --- INITIAL MATRICES ---
    A = [0,0,35315; 0.00003, 0.777, 0; 0, 0.071, 0.949]; % lionfish
    B = [0,0,3; 0.7, 0.1, 0; 0, 0.7, 0.6]; % predators

    lionfish_state = [100;100;100];
    predator_state = [10;10;10];

    sum_of_lionfish_states = sum(lionfish_state);
    sum_of_predator_states = sum(predator_state);

    lionfish_states = zeros(length(lionfish_state), Tmax);
    predator_states = zeros(length(predator_state), Tmax);
    sums_lionfish = zeros(1, Tmax);
    sums_predator = zeros(1, Tmax);

    % Track adult populations
    adult_lionfish_pop = zeros(1, Tmax);
    adult_predator_pop = zeros(1, Tmax);

    % --- SIMULATION LOOP ---
    for t = 1:Tmax
        A_modified = A;
        prob_predator_survival_modifier = 1 - exp(-beta * sum_of_lionfish_states / sum_of_predator_states);
        B_modified = B * prob_predator_survival_modifier;
        B_modified(1,3) = B_modified(1,3) * max(0, (1 - sum_of_predator_states/K));

        prob_not_eaten = min(1, exp(-alpha * sum_of_predator_states / sum_of_lionfish_states) + agility);
        for i = 1:3
            A_modified(i, :) = A_modified(i, :) * prob_not_eaten;
        end
        A_modified(1,3) = A_modified(1,3) * max(0, (1 - sum_of_lionfish_states/K));

        lionfish_states(:, t) = lionfish_state;
        predator_states(:, t) = predator_state;
        sums_lionfish(t) = sum_of_lionfish_states;
        sums_predator(t) = sum_of_predator_states;

        % Store adult populations
        adult_lionfish_pop(t) = lionfish_state(3);
        adult_predator_pop(t) = predator_state(3);

        lionfish_state = A_modified * lionfish_state;
        predator_state = B_modified * predator_state;

        sum_of_lionfish_states = sum(lionfish_state);
        sum_of_predator_states = sum(predator_state);
    end

   
end