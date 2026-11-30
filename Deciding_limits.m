clc;
clear;
close all;

%% Read Image

imageFolder = 'Dataset - Copy';

imageFiles = dir(fullfile(imageFolder,'*.jpg'));

if isempty(imageFiles)
    error('No JPG images found.');
end

imageNumber = 5;        % Change image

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

%% Region Properties

stats = regionprops(BW,...
    'BoundingBox',...
    'Area',...
    'Extent',...
    'Solidity',...
    'Eccentricity');

figure;
imshow(img);
title('All Connected Components');
hold on

for k = 1:length(stats)

    bb = stats(k).BoundingBox;

    rectangle('Position',bb,...
        'EdgeColor','r',...
        'LineWidth',2);

    text(bb(1),bb(2)-5,...
        num2str(k),...
        'Color','y',...
        'FontSize',10,...
        'FontWeight','bold');

end

hold off

%% Display Region Properties

fprintf('imageNumber5')
fprintf('\n-------------------------------------------------\n');
fprintf('Blob\tArea\tRatio\tExtent\tSolidity\n');
fprintf('-------------------------------------------------\n');

for k = 1:length(stats)

    bb = stats(k).BoundingBox;

    width  = bb(3);
    height = bb(4);

    ratio = width/height;

    fprintf('%d\t%.0f\t%.2f\t%.2f\t%.2f\n',...
        k,...
        stats(k).Area,...
        ratio,...
        stats(k).Extent,...
        stats(k).Solidity);

end