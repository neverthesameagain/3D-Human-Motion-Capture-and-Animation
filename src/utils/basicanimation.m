clear; clc;

% --- Load BVH file ---
filename = 'salsa.bvh';
[skeleton, time] = loadbvh(filename);

% --- Define joints to exclude ---
excludeNames = {

    'LeftToeBase', 'RightToeBase', ...
    'LeftFingerBase', 'RightFingerBase', ...
    'LeftHandIndex1', 'RightHandIndex1', ...
    'LThumb', 'RThumb', ''
};

% --- Joint name lookup ---
jointNames = {skeleton.name};
isValid = ~cellfun(@isempty, jointNames) & ~ismember(jointNames, excludeNames);
valid_joints = find(isValid);

getJoint = @(name) find(strcmp(jointNames, name));

% Get torso corners (safe in try-catch)
try
    LShoulder = getJoint('LeftArm');
    RShoulder = getJoint('RightArm');
    LHip      = getJoint('LeftUpLeg');
    RHip      = getJoint('RightUpLeg');
catch
    error('Required torso joints not found in BVH.');
end

% --- Setup figure ---
figure('Color', 'w');
axis equal;
grid on;
xlabel('X'); ylabel('Z'); zlabel('Y');
view(3);
title('BVH Skeleton (Upright, Cleaned)');

% --- Animation loop ---
nFrames = length(time);
fps = 1 / (time(2) - time(1));

for frame = 1:10:nFrames
    cla;

    % --- Plot valid bones ---
    for i = valid_joints
        parent = skeleton(i).parent;
        if parent > 0 && isValid(parent)
            % Get and rotate coordinates
            p1 = skeleton(i).Dxyz(:, frame);
            p2 = skeleton(parent).Dxyz(:, frame);

            p1 = [p1(1); p1(3); p1(2)];
            p2 = [p2(1); p2(3); p2(2)];

            % Draw bone
            plot3([p1(1), p2(1)], [p1(2), p2(2)], [p1(3), p2(3)], 'k-', 'LineWidth', 1.5);
            hold on;

            % Draw joint
            plot3(p1(1), p1(2), p1(3), 'ro', 'MarkerSize', 4, 'MarkerFaceColor', 'r');
        end
    end

    % --- Draw torso patch ---
    try
        pts = [skeleton(LShoulder).Dxyz(:, frame), ...
               skeleton(RShoulder).Dxyz(:, frame), ...
               skeleton(RHip).Dxyz(:, frame), ...
               skeleton(LHip).Dxyz(:, frame)];

        pts = pts([1 3 2], :);  % rotate Y<->Z
        fill3(pts(1,:), pts(2,:), pts(3,:), [0.2 0.6 1], ...
              'FaceAlpha', 0.3, 'EdgeColor', 'none');
    catch
        % Skip torso patch if missing
    end

    % --- View settings ---
    axis tight;
    view([45 20]);
    title(sprintf('Frame %d / %d', frame, nFrames));
    drawnow;
    pause(1 / fps);
end
