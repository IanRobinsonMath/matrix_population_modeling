A = [0,0,35315;0.00003,0.777,0;0,0.071,0.949]; % our favorite lionfish matrix
B = [0,0,3;0.7,0.1,0;0,0.7,0.6]; % Lefkovitch matrix for the mythical lionfish eater
alpha = 0.332307581953068; % higher alpha should correspond to higher predator efficiency
beta = alpha; % higher beta should correspond to higher predator efficiency
agility = 0.046171390631154; % on average, lionfish have an x% chance to evade an attack 
K = 1e12;


%A = [0,0,35315;0.00003,0.777,0;0,0.071,0.949]; % (what this program started with in case you want to revert to "factory settings")
%B = [0,0,3;0.7,0.1,0;0,0.7,0.6]; % (what this program started with in case you want to revert to "factory settings")
%lionfish_state = [100;100;100]; % (what this program started with in case you want to revert to "factory settings")
%predator_state = [10;10;10];    % (what this program started with in case you want to revert to "factory settings")
%Try alpha = beta = 1.08 to 1.09, agility =0.5, and K=1e12 with large Tmax
%Try alpha=beta=0.8918 agility = 0.3922, K=1e12 with large Tmax
%Try alpha = beta = 0.332307581953068 agility = 0.046171390631154, K=1e12 with large Tmax
%Try alpha = beta = 0.8338 agility = 0.3171, K=1e12 with large Tmax

lionfish_state = [100;100;100]; % initial larvae, juveniles, adults
predator_state = [10;10;10];    % initial juveniles, subadults, adults
sum_of_lionfish_states = sum(lionfish_state); % how many lionfish total
sum_of_predator_states = sum(predator_state); %how many predators total

Tmax = 150000; % number of time steps

% Preallocate storage
lionfish_states = zeros(length(lionfish_state), Tmax);
sums_lionfish = zeros(1, Tmax);
predator_states = zeros(length(predator_state), Tmax);
sums_predator = zeros(1, Tmax);

% --- MAIN SIMULATION LOOP ---
for t = 1:Tmax
    A_modified = A;
    prob_predator_survival_modifier = 1-exp(-beta*sum_of_lionfish_states/sum_of_predator_states);              
    % try replacing the right side of the above equation with max(0, 1 - beta / sum_of_lionfish_states);
    % try alpha =2, beta = 50, agility =0.75 as well as alpha = 0.05, beta = 50, agility = 0.05 for
    % something cool! 
    B_modified = B * prob_predator_survival_modifier;
    B_modified(1,3) = B_modified(1,3)*max(0,(1 - sum_of_predator_states/K)); %carrying capacity for predator reproduction

    for i = 1:3
        prob_not_eaten =  min(1, exp(-alpha*sum_of_predator_states/sum_of_lionfish_states)+agility);
        %modified type 1 (linear) response to model probability of not
        %being eaten by predators
        A_modified(i, :) = A_modified(i, :) * prob_not_eaten;
    end
    A_modified(1,3) = A_modified(1,3)*max(0,(1-sum_of_lionfish_states/K)); % carrying capacity for prey reproduction

    % store current state before updating
    lionfish_states(:, t) = lionfish_state;
    predator_states(:, t) = predator_state;
    sums_lionfish(t) = sum_of_lionfish_states;
    sums_predator(t) = sum_of_predator_states;

    % update state before loop begins again
    lionfish_state = A_modified * lionfish_state;
    sum_of_lionfish_states = sum(lionfish_state);
    predator_state = B_modified * predator_state;
    sum_of_predator_states = sum(predator_state);
end

% create time vector for plotting purposes
time = 1:Tmax;

% --- PLOTTING SECTION ---

% Total lionfish vs predator populations
figure;
plot(time, sums_lionfish, 'r-', 'LineWidth', 2); hold on;
plot(time, sums_predator, 'b--', 'LineWidth', 2);
xlabel('Time');
ylabel('Total Population');
title('Total Lionfish and Predator Populations Over Time');
legend({'Lionfish', 'Predators'}, 'Location', 'best');
grid on;

% Lionfish stages (larvae, juveniles, adults)
figure;
stage_names_lionfish = {'Larvae', 'Juveniles', 'Adults'};
for i = 1:3
    subplot(3, 1, i);
    plot(time, lionfish_states(i, :), 'r', 'LineWidth', 2);
    xlabel('Time');
    ylabel('Population');
    title(['Lionfish: ' stage_names_lionfish{i}]);
    grid on;
end

% Predator stages (juveniles, subadults, adults)
figure;
stage_names_predator = {'Juveniles', 'Subadults', 'Adults'};
for i = 1:3
    subplot(3, 1, i);
    plot(time, predator_states(i, :), 'b', 'LineWidth', 2);
    xlabel('Time');
    ylabel('Population');
    title(['Predator: ' stage_names_predator{i}]);
    grid on;
end

% Prompt user for time range to plot
disp('Select time range to plot adult populations.');
t_min = input('Enter the starting time step (e.g., 1): '); 
t_max = input(['Enter the ending time step (<= ' num2str(Tmax) '): ']);

% Validate input range
t_min = max(1, round(t_min));
t_max = min(Tmax, round(t_max));
if t_min >= t_max
    error('Invalid range: starting time must be less than ending time.');
end

% Extract adult populations for the selected time range
adult_lionfish = lionfish_states(3, t_min:t_max);
adult_predators = predator_states(3, t_min:t_max);

% Plot adult lionfish vs adult predators 
figure;
plot(adult_lionfish, adult_predators, 'bo', 'MarkerFaceColor', 'b', 'MarkerSize', 1); 
xlabel('Adult Lionfish Population');
ylabel('Adult Predator Population');
title(['Adult Lionfish vs. Adult Predators (Time ' num2str(t_min) ' to ' num2str(t_max) ')']);
grid on;

% Optionally, highlight the start and end points
hold on;
plot(adult_lionfish(1), adult_predators(1), 'go', 'MarkerFaceColor', 'g', 'MarkerSize', 5); % starting point
plot(adult_lionfish(end), adult_predators(end), 'rx', 'MarkerSize', 5, 'LineWidth', 1); % ending point
legend({'Points', 'Start', 'End'}, 'Location', 'best');