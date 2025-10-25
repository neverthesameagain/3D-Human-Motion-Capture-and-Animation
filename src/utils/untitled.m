clear; clc; close all;

% Load joint angle data
load('joint_angles.mat'); % Must contain struct "angles"

% === Settings ===
L_thigh = 0.4;
L_shin = 0.4;
L_foot = 0.2;
L_spine = 0.5;
L_neck = 0.2;
L_head = 0.2;
L_upperarm = 0.3;
L_forearm = 0.3;

% Extract angles (each is 3 x N)
hipAngles = angles.Hips;          % rotation of root (yaw, pitch, roll)
leftKnee = angles.LeftKnee;       % knee pitch
rightKnee = angles.RightKnee;
leftAnkle = angles.LeftAnkle;     % ankle pitch
rightAnkle = angles.RightAnkle;
leftArm = angles.LeftArm;         % shoulder (pitch, yaw, roll)
rightArm = angles.RightArm;
headAngles = angles.Head;         % head rotation
if isfield(angles, 'trans')
    trans = angles.trans;         % translation of hips
else
    trans = zeros(3, size(hipAngles, 2));
end

N = size(hipAngles, 2);

% === Animation Setup ===
figure;
axis equal;
grid on;
view(45, 20);
xlabel('X'); ylabel('Y'); zlabel('Z');
xlim([-1 1]); ylim([-1 1]); zlim([0 2]);
hold on;

% Define body lines and their color
lines = gobjects(10, 1); % preallocate
colors = linespace([0 0 1], [1 0 0], 10);

% Main animation loop
for i = 1:N
    cla;

    % Root position
    rootPos = trans(:, i);
    
    % Hip rotation (convert from Euler to rotation matrix)
    R_hip = eul2rotm(deg2rad(hipAngles(:, i)') , 'ZYX');  % yaw-pitch-roll

    % Torso
    torsoTop = rootPos + R_hip * [0; 0; L_spine];
    
    % Head
    R_head = R_hip * eul2rotm(deg2rad(headAngles(:, i)'), 'ZYX');
    headTop = torsoTop + R_head * [0; 0; L_neck + L_head];

    % Left Leg
    L_kneePos = rootPos + R_hip * [-0.1; 0; -L_thigh];
    R_knee = R_hip * roty(deg2rad(leftKnee(2, i)));
    L_anklePos = L_kneePos + R_knee * [0; 0; -L_shin];
    R_ankle = R_knee * roty(deg2rad(leftAnkle(2, i)));
    L_footPos = L_anklePos + R_ankle * [L_foot; 0; 0];

    % Right Leg
    R_kneePos = rootPos + R_hip * [0.1; 0; -L_thigh];
    Rknee = R_hip * roty(deg2rad(rightKnee(2, i)));
    R_anklePos = R_kneePos + Rknee * [0; 0; -L_shin];
    Rankle = Rknee * roty(deg2rad(rightAnkle(2, i)));
    R_footPos = R_anklePos + Rankle * [-L_foot; 0; 0];

    % Left Arm
    L_shoulder = torsoTop + R_hip * [-0.2; 0; 0];
    R_larm = R_hip * eul2rotm(deg2rad(leftArm(:, i)'), 'ZYX');
    L_elbow = L_shoulder + R_larm * [-L_upperarm; 0; 0];
    L_hand = L_elbow + R_larm * [-L_forearm; 0; 0];

    % Right Arm
    R_shoulder = torsoTop + R_hip * [0.2; 0; 0];
    R_rarm = R_hip * eul2rotm(deg2rad(rightArm(:, i)'), 'ZYX');
    R_elbow = R_shoulder + R_rarm * [L_upperarm; 0; 0];
    R_hand = R_elbow + R_rarm * [L_forearm; 0; 0];

    % Draw lines
    plot3([rootPos(1) torsoTop(1)], [rootPos(2) torsoTop(2)], [rootPos(3) torsoTop(3)], 'k', 'LineWidth', 3); % torso
    plot3([torsoTop(1) headTop(1)], [torsoTop(2) headTop(2)], [torsoTop(3) headTop(3)], 'm', 'LineWidth', 2); % head

    plot3([rootPos(1) L_kneePos(1)], [rootPos(2) L_kneePos(2)], [rootPos(3) L_kneePos(3)], 'b', 'LineWidth', 2); % L thigh
    plot3([L_kneePos(1) L_anklePos(1)], [L_kneePos(2) L_anklePos(2)], [L_kneePos(3) L_anklePos(3)], 'b', 'LineWidth', 2); % L shin
    plot3([L_anklePos(1) L_footPos(1)], [L_anklePos(2) L_footPos(2)], [L_anklePos(3) L_footPos(3)], 'b', 'LineWidth', 2); % L foot

    plot3([rootPos(1) R_kneePos(1)], [rootPos(2) R_kneePos(2)], [rootPos(3) R_kneePos(3)], 'r', 'LineWidth', 2); % R thigh
    plot3([R_kneePos(1) R_anklePos(1)], [R_kneePos(2) R_anklePos(2)], [R_kneePos(3) R_anklePos(3)], 'r', 'LineWidth', 2); % R shin
    plot3([R_anklePos(1) R_footPos(1)], [R_anklePos(2) R_footPos(2)], [R_anklePos(3) R_footPos(3)], 'r', 'LineWidth', 2); % R foot

    plot3([L_shoulder(1) L_elbow(1)], [L_shoulder(2) L_elbow(2)], [L_shoulder(3) L_elbow(3)], 'c', 'LineWidth', 2); % L upper arm
    plot3([L_elbow(1) L_hand(1)], [L_elbow(2) L_hand(2)], [L_elbow(3) L_hand(3)], 'c', 'LineWidth', 2); % L forearm

    plot3([R_shoulder(1) R_elbow(1)], [R_shoulder(2) R_elbow(2)], [R_shoulder(3) R_elbow(3)], 'g', 'LineWidth', 2); % R upper arm
    plot3([R_elbow(1) R_hand(1)], [R_elbow(2) R_hand(2)], [R_elbow(3) R_hand(3)], 'g', 'LineWidth', 2); % R forearm

    drawnow;
    pause(0.01); % Control animation speed
end

