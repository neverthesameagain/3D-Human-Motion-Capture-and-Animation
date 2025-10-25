% Load joint angles
load('joint_angles.mat');  % assumes struct called `angles`


% Set up joint hierarchy (same as your original humanoid structure)
jointNames = {'Hips', 'LeftUpLeg', 'LeftLeg', 'LeftFoot', ...
              'RightUpLeg', 'RightLeg', 'RightFoot', ...
              'Spine', 'Neck', 'Head', ...
              'LeftArm', 'LeftForeArm', ...
              'RightArm', 'RightForeArm'};

parents = containers.Map( ...
    {'Hips', 'LeftUpLeg', 'LeftLeg', 'LeftFoot', ...
     'RightUpLeg', 'RightLeg', 'RightFoot', ...
     'Spine', 'Neck', 'Head', ...
     'LeftArm', 'LeftForeArm', ...
     'RightArm', 'RightForeArm'}, ...
    {'', 'Hips', 'LeftUpLeg', 'LeftLeg', ...
     'Hips', 'RightUpLeg', 'RightLeg', ...
     'Hips', 'Spine', 'Neck', ...
     'Spine', 'LeftArm', ...
     'Spine', 'RightArm'});

% Segment lengths (approximate, as in rose curve humanoid)
lengths = containers.Map( ...
    {'Spine', 'Neck', 'Head', ...
     'LeftUpLeg', 'LeftLeg', 'LeftFoot', ...
     'RightUpLeg', 'RightLeg', 'RightFoot', ...
     'LeftArm', 'LeftForeArm', ...
     'RightArm', 'RightForeArm'}, ...
    [0.3, 0.2, 0.2, ...
     0.5, 0.5, 0.2, ...
     0.5, 0.5, 0.2, ...
     0.4, 0.4, ...
     0.4, 0.4]);

% Setup figure
figure; axis equal;
grid on;
view(3);
xlabel('X'); ylabel('Y'); zlabel('Z');
xlim([-2 2]); ylim([0 2]); zlim([-2 2]);
hold on;

% Initialize graphics handles
lines = struct();
for i = 1:length(jointNames)
    joint = jointNames{i};
    lines.(joint) = plot3(NaN, NaN, NaN, 'LineWidth', 2);
end

% Total frames
Nframes = size(jointAngles.Hips, 2);

% Forward kinematics function
function T = makehtransform(rot, trans)
    Rx = @(a)[1 0 0; 0 cos(a) -sin(a); 0 sin(a) cos(a)];
    Ry = @(a)[cos(a) 0 sin(a); 0 1 0; -sin(a) 0 cos(a)];
    Rz = @(a)[cos(a) -sin(a) 0; sin(a) cos(a) 0; 0 0 1];
    R = Rz(rot(3)) * Ry(rot(2)) * Rx(rot(1));
    T = [R, trans(:); 0 0 0 1];
end

% Main animation loop
for f = 1:Nframes
    % Store global transforms
    Tglobal = struct();

    % Hips as root
    rootPos = [0; 0.9; 0];  % Grounded hips
    rot = jointAngles.Hips(:, f);
    Tglobal.Hips = makehtransform(rot, rootPos);

    % Process joints in hierarchy order
    for i = 2:length(jointNames)
        joint = jointNames{i};
        parent = parents(joint);
        rot = jointAngles.(joint)(:, f);
        L = lengths(joint);

        % Offset is along local Y axis (up for torso, down for legs, out for arms)
        if contains(joint, 'Leg') || contains(joint, 'Foot')
            offset = [0; -L; 0];
        elseif contains(joint, 'Arm') || contains(joint, 'ForeArm')
            offset = [L; 0; 0] * (contains(joint, 'Left') * 2 - 1); % Left is +X, Right is -X
        elseif strcmp(joint, 'Head')
            offset = [0; L; 0];
        else  % Spine, Neck
            offset = [0; L; 0];
        end

        Tlocal = makehtransform(rot, offset);
        Tglobal.(joint) = Tglobal.(parent) * Tlocal;
    end

    % Update line segments
    for i = 2:length(jointNames)
        joint = jointNames{i};
        parent = parents(joint);

        pos1 = Tglobal.(parent)(1:3, 4);
        pos2 = Tglobal.(joint)(1:3, 4);

        set(lines.(joint), 'XData', [pos1(1) pos2(1)], ...
                           'YData', [pos1(2) pos2(2)], ...
                           'ZData', [pos1(3) pos2(3)]);
    end

    drawnow;
end
