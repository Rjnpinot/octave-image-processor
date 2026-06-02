% main.m
% Point d'entrée du projet - Processeur d'Image Octave
% Lance l'interface de traitement d'image avancée

% Nettoyer l'espace de travail et la console
clear all;
close all;
clc;

% Essayer d'utiliser le toolkit QT (recommandé), sinon utiliser FLTK
try
    graphics_toolkit('qt');
    disp('Toolkit QT chargé avec succès');
catch
    try
        graphics_toolkit('gnuplot');
        disp('Toolkit Gnuplot chargé avec succès');
    catch
        graphics_toolkit('fltk');
        disp('Toolkit FLTK chargé (fallback)');
        warning('Le toolkit FLTK est déprécié. Pour de meilleures performances, installez le support QT.');
    end
end

% Charger le package image (ESSENTIEL pour les fonctions de traitement)
try
    pkg load image;
    disp('Package image chargé avec succès');
catch
    error('Le package "image" doit être installé. Utilisez: pkg install -forge image');
end

% Ajouter tous les dossiers nécessaires au path
if exist('Operations', 'dir')
    addpath('Operations');
    addpath('Operations/base');
    addpath('Operations/lissage');
    addpath('Operations/contours');
    addpath('Operations/frequentiels');
    disp('Dossiers Operations ajoutés au path.');
else
    error('Le dossier Operations est introuvable. Veuillez créer la structure de dossiers.');
end

% Lancer l'interface graphique principale
image_processor();
