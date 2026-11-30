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

%% Threshold 1 : Otsu

level = graythresh(blackhat);

BW_Otsu = imbinarize(blackhat,level);

%% Threshold 2 : Adaptive

BW_Adaptive = imbinarize(blackhat,...
    'adaptive',...
    'ForegroundPolarity','bright',...
    'Sensitivity',0.50);

%% Threshold 3 : Manual

manualLevel = 0.20;

BW_Manual = imbinarize(blackhat,manualLevel);

%% Display

figure

subplot(2,2,1)
imshow(blackhat,[])
title('Blackhat')

subplot(2,2,2)
imshow(BW_Otsu)
title('Otsu Threshold')

subplot(2,2,3)
imshow(BW_Adaptive)
title('Adaptive Threshold')

subplot(2,2,4)
imshow(BW_Manual)
title(['Manual Threshold = ' num2str(manualLevel)])

% Otsu computes the threshold automatically from the image histogram.
% That makes it much more robust.

%%%%%%%%%%%%%%%% CHOSING OTSU %%%%%%%%%%%%%%%%%%%%