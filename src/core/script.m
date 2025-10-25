% animateStickFigure3D_scaled.m

clear; close all; clc;

%% Step 1: Import CSV Data
dataTable = readtable('landmarks_data.csv');

dataTable.frame = double(dataTable.frame);
dataTable.landmark_index = double(dataTable.landmark_index);
dataTable.x = double(dataTable.x);
dataTable.y = double(dataTable.y);
dataTable.z = double(dataTable.z);

frames = unique(dataTable.frame);
numFrames = length(frames);
numLandmarks = max(dataTable.landmark_index) + 1;

%% Step 2: Define Stick Figure Connections (1-indexed)
connections = [11+1, 13+1;
               13+1, 15+1;
               12+1, 14+1;
               14+1, 16+1;
               11+1, 12+1;
               23+1, 24+1;
               11+1, 23+1;
               12+1, 24+1;
               23+1, 25+1;
               25+1, 27+1;
               24+1, 26+1;
               26+1, 28+1];

%% Step 3: Compute Scaling Factor & Centering
all_x = dataTable.x;
all_y = dataTable.y;
all_z = dataTable.z;

x_min = min(all_x); x_max = max(all_x);
y_min = min(all_y); y_max = max(all_y);
z_min = min(all_z); z_max = max(all_z);

% Centering the figure
x_center = (x_max + x_min) / 2;
y_center = (y_max + y_min) / 2;
z_center = (z_max + z_min) / 2;

% Compute max range
max_range = max([x_max - x_min, y_max - y_min, z_max - z_min]);

% Scaling factor to fit within a unit cube [-1,1] in all dimensions
scale_factor = 2 / max_range;

%% Step 4: Setup the Figure
figure('Color', 'w', 'Position', [100, 100, 800, 600]);
axis vis3d;    
grid on;
xlabel('X (scaled)');
ylabel('Y (scaled)');
zlabel('Z (scaled)');
title('3D Stick Figure Animation');

% Adjust axis limits to fit a unit cube
xlim([-1, 1]);
ylim([-1, 1]);
zlim([-1, 1]);

% Flip Y-axis to match image coordinates
set(gca, 'YDir', 'reverse');

% Maintain aspect ratio
axis equal;

%% Step 5: Animate Frame by Frame
for f = 1:numFrames
    curFrame = frames(f);
    frameData = dataTable(dataTable.frame == curFrame, :);
    
    landmarks = NaN(numLandmarks, 3);
    for i = 1:height(frameData)
        idx = frameData.landmark_index(i) + 1;  % convert to 1-indexed
        % Apply centering and scaling
        landmarks(idx, :) = ([frameData.x(i), frameData.y(i), frameData.z(i)] - [x_center, y_center, z_center]) * scale_factor;
    end
    
    cla;  % Clear current axes
    hold on;
    
    % Plot each stick segment
    for i = 1:size(connections,1)
        pt1 = connections(i,1);
        pt2 = connections(i,2);
        if ~any(isnan(landmarks(pt1,:))) && ~any(isnan(landmarks(pt2,:)))
            plot3([landmarks(pt1,1), landmarks(pt2,1)], ...
                  [landmarks(pt1,2), landmarks(pt2,2)], ...
                  [landmarks(pt1,3), landmarks(pt2,3)], 'b-', 'LineWidth', 2);
        end
    end
    
    % Plot landmarks as red dots
    validIdx = ~any(isnan(landmarks),2);
    scatter3(landmarks(validIdx,1), landmarks(validIdx,2), landmarks(validIdx,3), ...
             50, 'r', 'filled');
    
    title(sprintf('Frame %d', curFrame));
    
    drawnow;
    pause(0.05);  % Adjust speed if needed
end
