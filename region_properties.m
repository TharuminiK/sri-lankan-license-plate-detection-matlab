clc;
clear;
close all;

%% Read Image

imageFolder = 'Dataset - Copy';

imageFiles = dir(fullfile(imageFolder,'*.jpg'));

if isempty(imageFiles)
    error('No JPG images found.');
end

imageNumber = 9;        % Change image

img = imread(fullfile(imageFolder,imageFiles(imageNumber).name));

%% Grayscale

gray = rgb2gray(img);

%% Selected Enhancement (Blackhat)

blackhat = imbothat(gray,...
    strel('rectangle',[15 15]));

%% Threshold : Otsu

level = graythresh(blackhat);
BW = imbinarize(blackhat,level);

%% MORPHOLOGY COMPARISON
% DILATION

SE(2,5) = strel('rectangle',[2 5]);
BW = imdilate(BW,SE(2,5));

% Closing Comparison

BW = imclose(BW,...
    strel('rectangle',[2 5]));

% Different minimum object sizes
BW500  = bwareaopen(BW,500);

figure;
imshow(img);
title('All Connected Components');

stats = regionprops(BW,...
    'BoundingBox',...
    'Area',...
    'Extent',...
    'Solidity',...
    'Eccentricity');

hold on

for k = 1:length(stats)

    rectangle( ...
        'Position', stats(k).BoundingBox,...
        'EdgeColor','r',...
        'LineWidth',2);

    text(stats(k).BoundingBox(1),...
         stats(k).BoundingBox(2)-5,...
         num2str(k),...
         'Color','y',...
         'FontSize',10,...
         'FontWeight','bold');

end

hold off

%%%%%%%%%%%%%%%% CHECKED %%%%%%%%%%%%%%%%%%%%%%