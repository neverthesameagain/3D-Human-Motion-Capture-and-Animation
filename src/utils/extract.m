% jointanglesextract.m
clear; clc;

% Load the BVH file using your loadbvh.m function
bvh = loadbvh('salsa.bvh');  % Replace with your actual filename

% Extract number of joints and frames
Njoints = numel(bvh);  % Total number of joints
Nframes = bvh(1).Nframes;  % Number of frames (assuming all joints have the same number of frames)

% Initialize structure to hold all joint angles
jointAngles = struct();

for j = 1:Njoints
    jointName = bvh(j).name;  % Get joint name

    % Extract rxyz angles for this joint
    angles = bvh(j).rxyz;  % Nframes x 3 (X, Y, Z rotation angles)

    % Store in the structure under the joint's name
    if isvarname(jointName)  % Check if joint name is a valid field name
        jointAngles.(jointName) = angles;
    else
        % Create a valid field name (e.g., replace spaces with underscores)
        safeName = matlab.lang.makeValidName(jointName);
        jointAngles.(safeName) = angles;
    end
end

% Save the joint angles to a .mat file
save('joint_angles.mat', 'jointAngles');

disp('Joint angles extracted and saved to joint_angles.mat');
