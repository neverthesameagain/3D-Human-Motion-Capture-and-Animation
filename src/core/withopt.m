% full_pipeline_kinematics.m
% A single script that loads 3D landmark data, computes joint angles,
% builds a simple skeletal model using average limb lengths, and animates
% the stick figure on a ground plane.

clear; close all; clc;

%% STEP 1: Load Landmark Data
% The CSV is assumed to have columns: frame, landmark_index, x, y, z
data = readtable('landmarks_data.csv');

% Define key landmark indices (MediaPipe indices, 0-indexed)
% We use these landmarks for a simplified model:
% Left: 11=shoulder, 13=elbow, 15=wrist, 23=hip, 25=knee, 27=ankle
% Right: 12=shoulder, 14=elbow, 16=wrist, 24=hip, 26=knee, 28=ankle

keyIndices = [11,12,13,14,15,16,23,24,25,26,27,28];

uniqueFrames = unique(data.frame);

%% STEP 2: Compute Average Limb Lengths
% We loop through frames (only those that have all key landmarks)
rightUpperArm = []; rightForearm = [];
leftUpperArm = []; leftForearm = [];
rightThigh = []; rightShin = [];
leftThigh = []; leftShin = [];
torsoLength = [];  % average distance between shoulders and hips

for f = uniqueFrames'
    frameData = data(data.frame == f, :);
    if all(ismember(keyIndices, frameData.landmark_index))
        % Helper function to get coordinate for a landmark
        getCoord = @(idx) [frameData.x(frameData.landmark_index==idx), ...
                           frameData.y(frameData.landmark_index==idx), ...
                           frameData.z(frameData.landmark_index==idx)];
        L_shoulder = getCoord(11); R_shoulder = getCoord(12);
        L_elbow    = getCoord(13); R_elbow    = getCoord(14);
        L_wrist    = getCoord(15); R_wrist    = getCoord(16);
        L_hip      = getCoord(23); R_hip      = getCoord(24);
        L_knee     = getCoord(25); R_knee     = getCoord(26);
        L_ankle    = getCoord(27); R_ankle    = getCoord(28);
        
        rightUpperArm(end+1) = norm(R_shoulder - R_elbow);
        rightForearm(end+1)  = norm(R_elbow - R_wrist);
        leftUpperArm(end+1)  = norm(L_shoulder - L_elbow);
        leftForearm(end+1)   = norm(L_elbow - L_wrist);
        rightThigh(end+1)    = norm(R_hip - R_knee);
        rightShin(end+1)     = norm(R_knee - R_ankle);
        leftThigh(end+1)     = norm(L_hip - L_knee);
        leftShin(end+1)      = norm(L_knee - L_ankle);
        
        torsoLength(end+1)   = (norm(R_shoulder - R_hip) + norm(L_shoulder - L_hip))/2;
    end
end

% Compute averages (if empty, use fallback values)
avg_right_upper_arm = mean(rightUpperArm);
avg_right_forearm = mean(rightForearm);
avg_left_upper_arm = mean(leftUpperArm);
avg_left_forearm = mean(leftForearm);
avg_right_thigh = mean(rightThigh);
avg_right_shin = mean(rightShin);
avg_left_thigh = mean(leftThigh);
avg_left_shin = mean(leftShin);
avg_torso = mean(torsoLength);

%% STEP 3: Compute Joint Angles per Frame
% We compute angles at the elbows and knees using the cosine law.
% Angle = acosd( dot(v1,v2)/(norm(v1)*norm(v2)) )
angle_between = @(A,B,C) acosd( dot(A-B, C-B) / (norm(A-B)*norm(C-B)) );

numFrames = length(uniqueFrames);
joint_angles = [];  % each row: [frame, right_elbow, left_elbow, right_knee, left_knee]
frame_list = [];

for f = uniqueFrames'
    frameData = data(data.frame==f, :);
    if all(ismember(keyIndices, frameData.landmark_index))
        getCoord = @(idx) [frameData.x(frameData.landmark_index==idx), ...
                           frameData.y(frameData.landmark_index==idx), ...
                           frameData.z(frameData.landmark_index==idx)];
        R_shoulder = getCoord(12); R_elbow = getCoord(14); R_wrist = getCoord(16);
        L_shoulder = getCoord(11); L_elbow = getCoord(13); L_wrist = getCoord(15);
        R_hip = getCoord(24); R_knee = getCoord(26); R_ankle = getCoord(28);
        L_hip = getCoord(23); L_knee = getCoord(25); L_ankle = getCoord(27);
        
        r_elbow_angle = angle_between(R_shoulder, R_elbow, R_wrist);
        l_elbow_angle = angle_between(L_shoulder, L_elbow, L_wrist);
        r_knee_angle = angle_between(R_hip, R_knee, R_ankle);
        l_knee_angle = angle_between(L_hip, L_knee, L_ankle);
        
        joint_angles = [joint_angles; r_elbow_angle, l_elbow_angle, r_knee_angle, l_knee_angle];
        frame_list = [frame_list; f];
    end
end

%% STEP 4: Define a Simplified Skeletal Model & Forward Kinematics
% We assume:
% - Pelvis (hip center) at origin [0,0,0].
% - Torso is vertical upward with length avg_torso.
% - Shoulders are offset horizontally.
% - Arms: We use the elbow angles only. We assume the shoulder joint remains at a fixed default orientation.
% - Legs: Similarly, we use knee angles only.
% You may need to adjust offsets for a better look.
shoulder_offset = 0.15;
hip_offset = 0.1;

%% STEP 5: Animate Using the Joint Angles
figure('Color','w','Position',[100,100,800,600]);
hold on;
grid on;
axis equal;
xlabel('X'); ylabel('Y'); zlabel('Z');
view(45,30);
title('Reanimated 3D Stick Figure Using Joint Angles');

% Draw a ground plane for reference
[Xg, Yg] = meshgrid(-1:0.1:1, -1:0.1:1);
Zg = zeros(size(Xg));
surf(Xg, Yg, Zg, 'FaceColor',[0.8 0.8 0.8],'EdgeAlpha',0.2);

% Number of frames in our reanimation (using only frames that had full data)
numAnimFrames = size(joint_angles,1);

for i = 1:numAnimFrames
    cla;
    
    % Extract angles for this frame (in degrees)
    r_elbow = joint_angles(i,1);
    l_elbow = joint_angles(i,2);
    r_knee = joint_angles(i,3);
    l_knee = joint_angles(i,4);
    
    % Base positions (model coordinates)
    pelvis = [0, 0, 0];  
    torso_top = pelvis + [0, 0, avg_torso];  % torso vertical upward
    % Shoulders (assumed horizontally offset from torso top)
    R_shoulder = torso_top + [-shoulder_offset, 0, 0];
    L_shoulder = torso_top + [shoulder_offset, 0, 0];
    % Hips (assumed horizontally offset from pelvis)
    R_hip = pelvis + [-hip_offset, 0, 0];
    L_hip = pelvis + [hip_offset, 0, 0];
    
    % For the arms, we assume a default orientation where the upper arm is horizontal.
    % Right arm:
    R_elbow = R_shoulder + [avg_right_upper_arm, 0, 0];  
    % Then the forearm rotates in the sagittal plane by the elbow angle.
    R_wrist = R_elbow + [avg_right_forearm*cosd(r_elbow), 0, -avg_right_forearm*sind(r_elbow)];
    
    % Left arm:
    L_elbow = L_shoulder + [ -avg_left_upper_arm, 0, 0];  % upper arm to left (negative x)
    L_wrist = L_elbow + [ avg_left_forearm*cosd(l_elbow), 0, -avg_left_forearm*sind(l_elbow)];
    
    % For the legs, assume the thigh is vertical downward.
    % Right leg:
    R_knee = R_hip + [0, 0, -avg_right_thigh];
    R_ankle = R_knee + [0, 0, -avg_right_shin*cosd(r_knee)] + [0, -avg_right_shin*sind(r_knee), 0];
    % Left leg:
    L_knee = L_hip + [0, 0, -avg_left_thigh];
    L_ankle = L_knee + [0, 0, -avg_left_shin*cosd(l_knee)] + [0, -avg_left_shin*sind(l_knee), 0];
    
    % Plot the skeleton segments:
    % Torso
    plot3([pelvis(1), torso_top(1)], [pelvis(2), torso_top(2)], [pelvis(3), torso_top(3)], 'k-', 'LineWidth', 3);
    % Shoulders line
    plot3([R_shoulder(1), L_shoulder(1)], [R_shoulder(2), L_shoulder(2)], [R_shoulder(3), L_shoulder(3)], 'k-', 'LineWidth', 2);
    % Right arm
    plot3([R_shoulder(1), R_elbow(1), R_wrist(1)], [R_shoulder(2), R_elbow(2), R_wrist(2)], [R_shoulder(3), R_elbow(3), R_wrist(3)], 'r-', 'LineWidth', 3);
    % Left arm
    plot3([L_shoulder(1), L_elbow(1), L_wrist(1)], [L_shoulder(2), L_elbow(2), L_wrist(2)], [L_shoulder(3), L_elbow(3), L_wrist(3)], 'r-', 'LineWidth', 3);
    % Right leg
    plot3([R_hip(1), R_knee(1), R_ankle(1)], [R_hip(2), R_knee(2), R_ankle(2)], [R_hip(3), R_knee(3), R_ankle(3)], 'g-', 'LineWidth', 3);
    % Left leg
    plot3([L_hip(1), L_knee(1), L_ankle(1)], [L_hip(2), L_knee(2), L_ankle(2)], [L_hip(3), L_knee(3), L_ankle(3)], 'g-', 'LineWidth', 3);
    
    % Mark joints
    joints_all = [pelvis; torso_top; R_shoulder; L_shoulder; R_elbow; L_elbow; R_wrist; L_wrist; R_hip; L_hip; R_knee; L_knee; R_ankle; L_ankle];
    scatter3(joints_all(:,1), joints_all(:,2), joints_all(:,3), 50, 'filled', 'k');
    
    title(sprintf('Frame %d', frame_list(i)));
    drawnow;
    pause(0.05);
end
