clc;
clear;
close all;

%% Folder

imageFolder = 'Dataset - Copy';

imageFiles = dir(fullfile(imageFolder,'*.jpg'));

if isempty(imageFiles)
    error('No JPG images found.');
end

%% Choose Image

imageNumber = 2;      % Change to test

img = imread(fullfile(imageFolder,imageFiles(imageNumber).name));

figure
imshow(img)
title('Original Image')

%% Gray

gray = rgb2gray(img);

gray = adapthisteq(gray);

%% Blackhat

blackhat = imbothat(gray,strel('rectangle',[15 15]));

%% Threshold

level = graythresh(blackhat);

BW = imbinarize(blackhat,level);

figure
subplot(2,2,1)
imshow(gray)
title('Gray')

subplot(2,2,2)
imshow(blackhat,[])
title('Blackhat')

subplot(2,2,3)
imshow(BW)
title('Binary')

%MORPHOLOGY 1

BW1 = BW;

BW1 = imdilate(BW1,strel('rectangle',[3 5]));

BW1 = imclose(BW1,strel('rectangle',[5 9]));

BW1 = bwareaopen(BW1,500);

BW1 = imfill(BW1, "holes");

%MORPHOLOGY 2

BW2 = BW;

% Connect neighbouring characters
BW2 = imdilate(BW2,strel('rectangle',[2 7]));

% Join characters into one plate
BW2 = imclose(BW2,strel('rectangle',[3 15]));

% Fill small gaps
BW2 = imfill(BW2,'holes');

% Remove tiny blobs
BW2 = bwareaopen(BW2,500);

% Slight erosion to recover shape
BW2 = imerode(BW2,strel('rectangle',[2 2]));

%MORPHOLOGY 3

BW3 = BW;

BW3 = imdilate(BW3,strel('rectangle',[2 15]));

BW3 = imclose(BW3,strel('rectangle',[3 7]));

BW3 = bwareaopen(BW3,500);

figure

subplot(2,2,1)
imshow(BW1)
title('Weak')

subplot(2,2,2)
imshow(BW2)
title('Medium')

subplot(2,2,3)
imshow(BW3)
title('Strong')

%SCORING ALL THE MORPHOLOGIES 

allBW = {BW1,BW2,BW3};
morphName = {'Weak','Medium','Strong'};

bestScore = -Inf;
bestBox = [];
bestMorphology = "";

imageCenterX = size(img,2)/2;
imageCenterY = size(img,1)/2;

for m = 1:3

    BWtemp = allBW{m};

    stats = regionprops(BWtemp,...
        'BoundingBox',...
        'Area',...
        'Extent',...
        'Solidity',...
        'Eccentricity');

    fprintf('\n====================================\n');
    fprintf('%s Morphology\n',morphName{m});
    fprintf('====================================\n');

    for k = 1:length(stats)

        bb = stats(k).BoundingBox;

        width = bb(3);
        height = bb(4);

        ratio = width/height;

        area = stats(k).Area;

        extent = stats(k).Extent;

        solidity = stats(k).Solidity;

        centerX = bb(1)+width/2;
        centerY = bb(2)+height/2;

        %-------------------------------------------------------
        % Reject impossible blobs first
        %-------------------------------------------------------
        
        if area < 300
            continue
        end
        
        if ratio < 1.2 || ratio > 6
            continue
        end
        
        if extent < 0.12
            continue
        end
        
        if solidity < 0.10
            continue
        end
        
        %-------------------------------------------------------
        % Score
        %-------------------------------------------------------
        
        score = 0;
        
        %% 1. Aspect Ratio (Most Important)
        
        idealRatio = 3.0;
        score = score + max(0,60*(1-abs(ratio-idealRatio)/2));
        
        %% 2. Blob near image centre
        
        score = score + ...
                50*(1-abs(centerX-imageCenterX)/imageCenterX);
        
        score = score + ...
                30*(1-abs(centerY-imageCenterY)/imageCenterY);
        
        %% 3. Extent
        
        score = score + extent*40;
        
        %% 4. Solidity
        
        score = score + solidity*35;
        
        %% 5. Area
        
        idealArea = 6000;
        score = score + max(0,25*(1-abs(area-idealArea)/idealArea));
        
        %% 6. Eccentricity
        
        score = score + stats(k).Eccentricity*20;
        
        %% Penalties
        
        if area > 50000
            score = score - 20;
        end
        
        if ratio > 4.8
            score = score - 15;
        end
        
        fprintf('Blob %2d  Area=%6.0f  Ratio=%5.2f  Ext=%.2f  Sol=%.2f  Score=%6.2f\n',...
                k,area,ratio,extent,solidity,score);

        % Save the best blob

        if score > bestScore
        
            bestScore = score;
            bestBox = bb;
            bestMorphology = morphName{m};
            bestArea = area;
        
        end

    end

end

%final result

figure
imshow(img)
hold on

if ~isempty(bestBox)

    x = bestBox(1);
    y = bestBox(2);
    w = bestBox(3);
    h = bestBox(4);
    
    % If only characters are detected,
    % enlarge the box horizontally.
    if w/h < 2.8
    
        expand = 2.2*h;
    
        x = max(1,x-expand);
    
        w = min(size(img,2)-x,...
                w+2*expand);
    
    end
    
    %-------------------------------------------------
    % Crop oversized detections
    %-------------------------------------------------
    
    % Oversized detection (plate + grille)
    
    if bestArea > 25000
    
        x = x + 0.12*w;
        w = 0.76*w;
    
        y = y + 0.15*h;
        h = 0.70*h;
    
    end
    
    bestBox = [x y w h];

    % Find the connected component corresponding to bestBox 
    rectangle(...
        'Position',bestBox,...
        'EdgeColor','b',...
        'LineWidth',3);

    title('Stage 1 Detection');

    fprintf('\n====================================\n');
    fprintf('Winning Morphology : %s\n',char(bestMorphology));
    fprintf('Best Score         : %.2f\n',bestScore);

else

    title('No Plate Found');

end

hold off