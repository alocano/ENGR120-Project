% Name: Althaea Locano
% Date: 5 December 2025
% Assignment: Develop a probability model that simulates the
% Left-Right-Center (LRC) game, producing probabilities and statistics
% related to various game outcomes, including game length and player win
% probabilities as a function of the number of players and player starting
% position.

% Initialization: variables will be fixed to the min players and a certain
% amount of simulations to run. Starting chips will be the same as the
% normal game.
num_players = 3;
starting_chips = 3;
num_simulations = 10000;

% Initialize data storage arrays
game_lengths = zeros(num_simulations, 1);
winners = zeros(num_simulations, 1);

fprintf('Starting LRC Game Simulation...\n');
fprintf('Number of players: %d\n', num_players);
fprintf('Starting chips per player: %d\n', starting_chips);
fprintf('Number of simulations: %d\n\n', num_simulations);

% Game Loop
% Run all simulations
for sim = 1:num_simulations
    
    % Initialize game state for this simulation
    chips = ones(num_players, 1) * starting_chips;      % Each player starts with 3 chips
    center_pot = 0;                                     % Center pot starts empty
    current_player = 1;                                 % Player 1 
    turn_count = 0;                                     % Initial # of turns
    
    % Game loop - continues until only one player has chips
    while sum(chips > 0) > 1
        turn_count = turn_count + 1;
        
        % Determine number of dice to roll (max 3, or number of chips if less)
        num_dice = min(chips(current_player), 3);
        
        % Only roll if player has chips
        if num_dice > 0
            % Simulate dice rolls
            % 1 = Left, 2 = Right, 3 = Center, 4-6 = Dot (keep)
            dice_rolls = randi(6, num_dice, 1);
            
            % Process each die roll
            for die = 1:num_dice
                % Transfer chip to left neighbor
                if dice_rolls(die) == 1 
                    chips(current_player) = chips(current_player) - 1;
                    left_player = mod(current_player - 2, num_players) + 1;
                    chips(left_player) = chips(left_player) + 1;
                    
                % Transfer chip to right neighbor    
                elseif dice_rolls(die) == 2
                    chips(current_player) = chips(current_player) - 1;
                    right_player = mod(current_player, num_players) + 1;
                    chips(right_player) = chips(right_player) + 1;
                
                % Transfer chip to the pot
                elseif dice_rolls(die) == 3
                    chips(current_player) = chips(current_player) - 1;
                    center_pot = center_pot + 1;
                end
                % If dice_rolls(die) >= 4, it's a dot, so keep the chip
            end
        end
        
        % Move to next player
        current_player = mod(current_player, num_players) + 1;
        
        % Max number of turns is 10000
        if turn_count > 10000
            warning('Game %d exceeded maximum turn count', sim);
            break;
        end
    end
    
    % Record results 
    game_lengths(sim) = turn_count;
    winners(sim) = find(chips > 0, 1);  % Winner is the player with chips remaining
end

fprintf('Game complete!\n\n');

% Analysis
% Calculate statistics for game length
avg_game_length = mean(game_lengths);
std_game_length = std(game_lengths);
min_game_length = min(game_lengths);
max_game_length = max(game_lengths);
median_game_length = median(game_lengths);

% Calculate win probabilities by position
win_counts = zeros(num_players, 1);
for pos = 1:num_players
    win_counts(pos) = sum(winners == pos);
end
win_probabilities = win_counts / num_simulations;

% Display summary statistics
fprintf('--- Game Length Statistics ---\n');
fprintf('Average game length: %.2f turns\n', avg_game_length);
fprintf('Standard deviation: %.2f turns\n', std_game_length);
fprintf('Median game length: %.0f turns\n', median_game_length);
fprintf('Minimum game length: %d turns\n', min_game_length);
fprintf('Maximum game length: %d turns\n', max_game_length);
fprintf('\n');

fprintf('--- Win Probability by Starting Position ---\n');
for pos = 1:num_players
    fprintf('Position %d: %.2f%% (%d wins)\n', pos, ...
        win_probabilities(pos) * 100, win_counts(pos));
end
fprintf('\n');



% Visualization: One figure with multiple subplots

% Plot 1: Histogram of game lengths
subplot(2, 2, 1);
histogram(game_lengths, 50, 'FaceColor', [0.2 0.6 0.8], 'EdgeColor', 'black');
hold on;
xline(avg_game_length, 'r--', 'LineWidth', 2, 'Label', sprintf('Mean: %.1f', avg_game_length));
xline(median_game_length, 'g--', 'LineWidth', 2, 'Label', sprintf('Median: %.0f', median_game_length));
hold off;
xlabel('Game Length (turns)');
ylabel('Frequency');
title('Distribution of Game Lengths');
grid on;

% Plot 2: Win probability by position
subplot(2, 2, 2);
bar(1:num_players, win_probabilities * 100, 'FaceColor', [0.8 0.4 0.2]);
hold on;
yline(100/num_players, 'r--', 'LineWidth', 2, 'Label', 'Expected (Fair)');
hold off;
xlabel('Starting Position');
ylabel('Win Probability (%)');
title('Win Probability by Starting Position');
ylim([0 max(win_probabilities * 100) * 1.2]);
grid on;


% Plot 3: Cumulative distribution of game lengths
subplot(2, 2, 3);
sorted_lengths = sort(game_lengths);
cumulative_prob = (1:num_simulations) / num_simulations * 100;
plot(sorted_lengths, cumulative_prob, 'LineWidth', 2);
xlabel('Game Length (turns)');
ylabel('Cumulative Probability (%)');
title('Cumulative Distribution of Game Lengths');
grid on;

% Add percentile markers
hold on;
percentiles = [25, 50, 75];
for p = percentiles
    pct_value = prctile(game_lengths, p);
    plot(pct_value, p, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    text(pct_value, p+3, sprintf('%dth: %.0f', p, pct_value));
end
hold off;

% Plot 4: Game length over simulation time
subplot(2, 2, 4);
scatter(1:num_simulations, game_lengths, 1, [0.3 0.3 0.3], '.');
hold on;

% Every 100 sims
window = 100;
running_avg = movmean(game_lengths, window);
plot(1:num_simulations, running_avg, 'r-', 'LineWidth', 2);
yline(avg_game_length, 'b--', 'LineWidth', 2, 'Label', 'Overall Mean');
hold off;
xlabel('Simulation Number');
ylabel('Game Length (turns)');
title('Game Length Progression with Running Average');
grid on;

% Add text with quartile info
q1 = prctile(game_lengths, 25);
q3 = prctile(game_lengths, 75);
iqr = q3 - q1;
text_str = sprintf('Q1: %.0f\nQ2: %.0f\nQ3: %.0f\nIQR: %.0f', ...
    q1, median_game_length, q3, iqr);
text(0.02, 1.3, text_str, 'Units', 'normalized', 'FontSize', 10, ...
    'BackgroundColor', 'white', 'EdgeColor', 'black');

% Title
sgtitle(sprintf('LRC Game Analysis: %d Players, %d Simulations', ...
    num_players, num_simulations), 'FontSize', 14, 'FontWeight', 'bold');