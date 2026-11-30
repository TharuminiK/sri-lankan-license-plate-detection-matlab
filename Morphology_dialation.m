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

SE1 = strel('rectangle',[1 3]);

SE2 = strel('rectangle',[2 5]);

SE3 = strel('rectangle',[3 7]);

SE4 = strel('rectangle',[3 9]);

SE5 = strel('rectangle',[5 11]);

BW1 = imdilate(BW,SE1);

BW2 = imdilate(BW,SE2);

BW3 = imdilate(BW,SE3);

BW4 = imdilate(BW,SE4);

BW5 = imdilate(BW,SE5);

figure('Name','Dilation Kernel Comparison','NumberTitle','off');

subplot(2,3,1)
imshow(BW)
title('Original Binary')

subplot(2,3,2)
imshow(BW1)
title('Dilation [1 × 3]')

subplot(2,3,3)
imshow(BW2)
title('Dilation [2 × 5]')

subplot(2,3,4)
imshow(BW3)
title('Dilation [3 × 7]')

subplot(2,3,5)
imshow(BW4)
title('Dilation [3 × 9]')

subplot(2,3,6)
imshow(BW5)
title('Dilation [5 × 11]')

%%%%%%%%%%%% CHOOSE [2 5] %%%%%%%%%%%%%%%%%