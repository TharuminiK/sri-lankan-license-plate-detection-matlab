clc;
clear;
close all;

%% Read Image

imageFolder = 'Dataset - Copy';

imageFiles = dir(fullfile(imageFolder,'*.jpg'));

if isempty(imageFiles)
    error('No JPG images found.');
end

imageNumber = 8;        % Change image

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
BW100  = bwareaopen(BW,100);
BW250  = bwareaopen(BW,250);
BW500  = bwareaopen(BW,500);
BW750  = bwareaopen(BW,750);
BW1000 = bwareaopen(BW,1000);

%% Display

figure;

subplot(2,3,1)
imshow(BW)
title('Before bwareaopen')

subplot(2,3,2)
imshow(BW100)
title('Min Area = 100')

subplot(2,3,3)
imshow(BW250)
title('Min Area = 250')

subplot(2,3,4)
imshow(BW500)
title('Min Area = 500')

subplot(2,3,5)
imshow(BW750)
title('Min Area = 750')

subplot(2,3,6)
imshow(BW1000)
title('Min Area = 1000')

%%%%%%%%%%%%%%% CHOSE 500 %%%%%%%%%%%%%%%%%%%