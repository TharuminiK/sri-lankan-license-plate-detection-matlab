clc;
clear;
close all;

%% SCORING PARAMETERS

AREA_WEIGHT = 35;
RATIO_WEIGHT = 60;
EXTENT_WEIGHT = 10;
SOLIDITY_WEIGHT = 10;
ECC_WEIGHT = 10;
CENTERX_WEIGHT = 15;
CENTERY_WEIGHT = 10;

%% Read Image

imageFolder = 'Dataset - Copy';

imageFiles = dir(fullfile(imageFolder,'*.jpg'));

if isempty(imageFiles)
    error('No JPG images found.');
end

imageNumber = 4;        % Change image

img = imread(fullfile(imageFolder,imageFiles(imageNumber).name));

%% Grayscale

gray = rgb2gray(img);

%% Selected Enhancement (Blackhat)

blackhat = imbothat(gray,...
    strel('rectangle',[15 15]));

%% Threshold : Otsu

level = graythresh(blackhat);
BinaryImage = imbinarize(blackhat,level);

%% MORPHOLOGY COMPARISON
% DILATION

SE(2,7) = strel('rectangle',[2 7]);
BinaryImage = imdilate(BinaryImage,SE(2,7));

% Closing Comparison

BinaryImage = imclose(BinaryImage,...
    strel('rectangle',[2 7]));

% New merging
BinaryImage = imdilate(BinaryImage, strel('line',30,0));
BinaryImage = imerode(BinaryImage, strel('line',30,0));

% Different minimum object sizes
BinaryImage  = bwareaopen(BinaryImage,500);

figure
imshow(BinaryImage)
title('Output after morphology')


% REGION PROPERTIES

stats = regionprops(BinaryImage,...
    'BoundingBox',...
    'Area',...
    'Extent',...
    'Solidity',...
    'Eccentricity');
largestArea = max([stats.Area]);
bestScore = -inf;
bestBox = [];
bestBlob = 0;
bestGroup = 0;

imageCenterX = size(img,2)/2;
imageCenterY = size(img,1)/2;

fprintf('\n-------------------------------------------------------------\n');
fprintf('Blob\tGroup\tArea\tRatio\tScore\n');
fprintf('-------------------------------------------------------------\n');

group1Area = [];
group1Ratio = [];

group2Area = [];
group2Ratio = [];

group3Area = [];
group3Ratio = [];

allAreas = [stats.Area];

for k = 1:length(stats)

    bb = stats(k).BoundingBox;

    figure;
    imshow(img);
    hold on;
    
    rectangle('Position',bb,...
        'EdgeColor','r',...
        'LineWidth',3);
    
    title(sprintf('Blob %d',k));
    
    hold off;

    width = bb(3);
    height = bb(4);

    area = stats(k).Area;
    ratio = width/height;
    extent = stats(k).Extent;
    solidity = stats(k).Solidity;
    eccentricity = stats(k).Eccentricity;

    centerX = bb(1)+width/2;
    centerY = bb(2)+height/2;

    group = 0;


% GROUP 1

if area>=300 && area<=15000 && ...
   ratio>=1.0 && ratio<=2.3 && ...
   extent>=0.50 && ...
   solidity>=0.60

    group = 1;

    group1Area(end+1) = area;
    group1Ratio(end+1) = ratio;


% GROUP 2

elseif area>=500 && area<=20000 && ...
       ratio>2.0 && ratio<=5.0 && ...
       extent>=0.45 && ...
       solidity>=0.55

    group = 2;

    group2Area(end+1) = area;
    group2Ratio(end+1) = ratio;


% GROUP 3

elseif area>=300 && area<=50000 && ...
       ratio>4 && ratio<=12 && ...
       extent>=0.25 && ...
       solidity>=0.35

    group = 3;

    group3Area(end+1) = area;
    group3Ratio(end+1) = ratio;

end

    %% Reject blobs outside all groups

    if group==0
        continue
    end

    
    % SCORING
    score = 0;

    % Area score
    score = score + AREA_WEIGHT*(area/largestArea);

    % Ratio score
    if group==1

        idealRatio = 1.7;

    elseif group==2

        idealRatio = 3.5;

    else

        idealRatio = 7;

    end

    score = score + ...
        max(0,RATIO_WEIGHT*(1-abs(ratio-idealRatio)/idealRatio));

   
    % Shape score

    score = score + extent*EXTENT_WEIGHT;
    score = score + solidity*SOLIDITY_WEIGHT;
    score = score + eccentricity*ECC_WEIGHT;

    
    % Position score
   
    score = score + ...
        15*(1-abs(centerX-imageCenterX)/imageCenterX);

    score = score + ...
        10*(1-abs(centerY-imageCenterY)/imageCenterY);

    fprintf('Blob %d\n',k);
    fprintf('Area        : %.0f\n',area);
    fprintf('Ratio       : %.2f\n',ratio);
    fprintf('Extent      : %.2f\n',extent);
    fprintf('Solidity    : %.2f\n',solidity);
    fprintf('Eccentricity: %.2f\n',eccentricity);
    fprintf('Score       : %.2f\n\n',score);

   
    % Save best blob

    if score > bestScore

        bestScore = score;
        bestBox = bb;
        bestBlob = k;
        bestGroup = group;

    end

end

fprintf('\n=========================================\n');
fprintf('BEST DETECTION\n');
fprintf('=========================================\n');

fprintf('Blob  : %d\n', bestBlob);
fprintf('Group : %d\n', bestGroup);
fprintf('Score : %.2f\n', bestScore);

fprintf('\n=========================================\n');
fprintf('MEDIAN VALUES FOR THIS IMAGE\n');
fprintf('=========================================\n');

fprintf('Group 1\n');
fprintf('Median Area  = %.2f\n', median(group1Area));
fprintf('Median Ratio = %.2f\n\n', median(group1Ratio));

fprintf('Group 2\n');
fprintf('Median Area  = %.2f\n', median(group2Area));
fprintf('Median Ratio = %.2f\n\n', median(group2Ratio));

fprintf('Group 3\n');
fprintf('Median Area  = %.2f\n', median(group3Area));
fprintf('Median Ratio = %.2f\n\n', median(group3Ratio));


% FINAL DETECTION

figure;
imshow(img);
title('Detected License Plate');
hold on;

if ~isempty(bestBox)

    rectangle('Position',bestBox,...
        'EdgeColor','g',...
        'LineWidth',3);

end

hold off;