% ==============================================
% PROCESSEUR D'IMAGE OCTAVE - INTERFACE MODERNE
% ==============================================
% Fonction principale de l'application de traitement d'image
% Interface graphique avec historique des actions et histogrammes

function image_processor()
    % Vérification du package requis
    if ~exist('imread', 'file')
        error('Le package "image" doit être installé. Utilisez: pkg install -forge image');
    end

    % Variables globales
    global original_image processed_image last_filter ui_elements history_list histogram_visible;
    original_image = [];  % Stocke l'image originale chargée
    processed_image = []; % Stocke l'image après traitement
    last_filter = [];     % Stocke le dernier filtre appliqué
    ui_elements = struct(); % Structure pour stocker les éléments d'interface
    history_list = {};    % Cell array pour l'historique des actions
    histogram_visible = false; % Nouvelle variable pour suivre l'état de l'histogramme

    % Création de la fenêtre avec style moderne
    screen_size = get(0, 'ScreenSize'); % Obtenir la taille de l'écran
    win_width = min(1400, screen_size(3)*0.95); % Largeur de la fenêtre (max 95% écran)
    win_height = min(850, screen_size(4)*0.95); % Hauteur de la fenêtre (max 95% écran)

    % Création de la figure principale
    fig = figure('Name', 'Processeur d''Image Octave', 'NumberTitle', 'off', ...
        'Position', [(screen_size(3)-win_width)/2, (screen_size(4)-win_height)/2, win_width, win_height], ...
        'MenuBar', 'none', 'ToolBar', 'none', 'ResizeFcn', @resize_ui, ...
        'Color', [0.96 0.96 0.96], 'DockControls', 'off');

    create_modern_ui(fig); % Création de l'interface utilisateur

    % ================================
    % FONCTIONS IMBRIQUEES
    % ================================

    function create_modern_ui(parent)
        % Configuration des couleurs modernes pour l'interface
        primary_color = [0.2 0.4 0.8];   % Couleur primaire (bleu)
        secondary_color = [0.9 0.95 1];  % Couleur secondaire (bleu clair)
        accent_color = [0.9 0.5 0.1];    % Couleur d'accent (orange)
        dark_bg = [0.15 0.15 0.2];       % Fond sombre pour les zones d'affichage
        light_bg = [0.98 0.98 0.98];     % Fond clair pour les panneaux de contrôle

        % ==================== PANEAU DE CONTRÔLE (GAUCHE) ====================
        % Panneau pour les contrôles et informations
        control_panel = uipanel(parent, 'Title', 'CONTRÔLES', 'Units', 'normalized', ...
            'Position', [0.01, 0.01, 0.23, 0.98], 'BackgroundColor', light_bg, ...
            'FontWeight', 'bold', 'FontSize', 11, 'ForegroundColor', primary_color, ...
            'HighlightColor', primary_color, 'BorderType', 'line', 'BorderWidth', 1);
        ui_elements.control_panel = control_panel;

        % ==================== PANEAU DE VISUALISATION (CENTRE) ====================
        % Panneau principal pour afficher les images
        img_panel = uipanel(parent, 'Title', 'VISUALISATION', 'Units', 'normalized', ...
            'Position', [0.25, 0.01, 0.50, 0.98], 'BackgroundColor', dark_bg, ...
            'ForegroundColor', [1 1 1], 'FontWeight', 'bold', 'FontSize', 11, ...
            'BorderType', 'line', 'BorderWidth', 1);
        ui_elements.img_panel = img_panel;

        % ==================== PANEAU HISTORIQUE (DROITE HAUT) ====================
        % Panneau pour afficher l'historique des actions
        history_panel = uipanel(parent, 'Title', 'HISTORIQUE DES ACTIONS', 'Units', 'normalized', ...
            'Position', [0.76, 0.51, 0.23, 0.48], 'BackgroundColor', light_bg, ...
            'ForegroundColor', primary_color, 'FontWeight', 'bold', 'FontSize', 11, ...
            'BorderType', 'line', 'BorderWidth', 1);
        ui_elements.history_panel = history_panel;

        % ==================== PANEAU HISTOGRAMMES (DROITE BAS) ====================
        % Panneau pour afficher les histogrammes (caché initialement)
        hist_panel = uipanel(parent, 'Title', 'HISTOGRAMMES', 'Units', 'normalized', ...
            'Position', [0.76, 0.01, 0.23, 0.48], 'BackgroundColor', light_bg, ...
            'ForegroundColor', primary_color, 'FontWeight', 'bold', 'FontSize', 11, ...
            'BorderType', 'line', 'BorderWidth', 1, 'Visible', 'off'); % Caché initialement
        ui_elements.hist_panel = hist_panel;

        % ==================== AXES POUR IMAGES ORIGINALES ET TRAITÉES ====================
        % Axe pour l'image originale
        ax_original = axes('Parent', img_panel, 'Units', 'normalized', ...
            'Position', [0.05, 0.51, 0.9, 0.45], 'Box', 'on', ...
            'XColor', [0.7 0.7 0.7], 'YColor', [0.7 0.7 0.7]);
        title(ax_original, 'Image Originale', 'Color', [1 1 1], 'FontWeight', 'bold');
        axis(ax_original, 'image'); % Conserver les proportions de l'image
        axis(ax_original, 'off');   % Cacher les axes
        ui_elements.ax_original = ax_original;

        % Axe pour l'image traitée
        ax_processed = axes('Parent', img_panel, 'Units', 'normalized', ...
            'Position', [0.05, 0.02, 0.9, 0.45], 'Box', 'on', ...
            'XColor', [0.7 0.7 0.7], 'YColor', [0.7 0.7 0.7]);
        title(ax_processed, 'Image Traitée', 'Color', [1 1 1], 'FontWeight', 'bold');
        axis(ax_processed, 'image'); % Conserver les proportions de l'image
        axis(ax_processed, 'off');   % Cacher les axes
        ui_elements.ax_processed = ax_processed;

        % ==================== AXES POUR HISTOGRAMMES (INITIALISÉS MAIS CACHÉS) ====================
        % Axe pour l'histogramme de l'image originale
        ax_hist_original = axes('Parent', hist_panel, 'Units', 'normalized', ...
            'Position', [0.1, 0.55, 0.8, 0.40], 'Box', 'on', 'Visible', 'off');
        title(ax_hist_original, 'Histogramme Original', 'FontWeight', 'bold', 'FontSize', 10);
        xlabel('Niveaux de gris');
        ylabel('Fréquence');
        grid on;
        ui_elements.ax_hist_original = ax_hist_original;

        % Axe pour l'histogramme de l'image traitée
        ax_hist_processed = axes('Parent', hist_panel, 'Units', 'normalized', ...
            'Position', [0.1, 0.05, 0.8, 0.40], 'Box', 'on', 'Visible', 'off');
        title(ax_hist_processed, 'Histogramme Traité', 'FontWeight', 'bold', 'FontSize', 10);
        xlabel('Niveaux de gris');
        ylabel('Fréquence');
        grid on;
        ui_elements.ax_hist_processed = ax_hist_processed;

        % ==================== LISTE D'HISTORIQUE ====================
        % Listbox pour afficher l'historique des actions
        history_listbox = uicontrol(history_panel, 'Style', 'listbox', ...
            'Units', 'normalized', 'Position', [0.05, 0.05, 0.9, 0.9], ...
            'FontSize', 9, 'BackgroundColor', [1 1 1], 'ForegroundColor', [0.2 0.2 0.2]);
        ui_elements.history_listbox = history_listbox;

        % ==================== BOUTONS DE CONTRÔLE ====================
        % Style commun pour tous les boutons
        btn_style = {'FontWeight', 'bold', 'FontSize', 10, 'ForegroundColor', [0.1 0.1 0.1]};

        % Bouton pour charger une image
        btn_load = uicontrol(control_panel, 'Style', 'pushbutton', 'String', 'Charger Image', ...
            'Units', 'normalized', 'Position', [0.05, 0.88, 0.9, 0.06], ...
            btn_style{:}, 'Callback', @(~,~) load_image(), ...
            'BackgroundColor', [0.7 0.85 1], 'tooltipstring', 'Charger une image depuis le disque');
        ui_elements.btn_load = btn_load;

        % Bouton pour sauvegarder l'image traitée
        btn_save = uicontrol(control_panel, 'Style', 'pushbutton', 'String', 'Sauvegarder', ...
            'Units', 'normalized', 'Position', [0.05, 0.81, 0.9, 0.06], ...
            btn_style{:}, 'Callback', @(~,~) save_image(), ...
            'BackgroundColor', [0.8 1 0.9], 'tooltipstring', 'Sauvegarder l''image traitée');
        ui_elements.btn_save = btn_save;

        % ==================== MENU DES OPÉRATIONS ====================
        % Liste de toutes les opérations disponibles
        operations = {
            '--- OPÉRATIONS DE BASE ---', ...
            '1. Niveau de Gris', ...           % Conversion RGB vers niveaux de gris
            '2. Rotation', ...                 % Rotation d'image
            '3. Redimensionnement', ...        % Redimensionnement d'image
            '4. Reflexion', ...                % Réflexion horizontale/verticale
            '5. Découpage', ...                % Découpage d'une région d'intérêt
            '6. Canal Rouge', ...              % Extraction du canal rouge
            '7. Canal Vert', ...               % Extraction du canal vert
            '8. Canal Bleu', ...               % Extraction du canal bleu
            '9. Histogramme', ...              % Affichage de l'histogramme
            '10. Négatif', ...                 % Inversion des couleurs
            '11. Ajuster Contraste', ...       % Ajustement du contraste
            '--- FILTRES DE LISSAGE ---', ...
            '12. Filtre Gaussien', ...         % Filtre gaussien pour lissage
            '13. Filtre Moyenneur', ...        % Filtre moyenneur pour lissage
            '14. Filtre Médian', ...           % Filtre médian pour réduction bruit
            '15. Filtre Bilatéral', ...        % Filtre bilatéral pour lissage préservant contours
            '--- DÉTECTION DE CONTOURS ---', ...
            '16. Filtre Laplacien', ...        % Détection contours par Laplacien
            '17. Filtre Sobel', ...            % Détection contours par Sobel
            '18. Filtre Prewitt', ...          % Détection contours par Prewitt
            '19. Filtre Canny', ...            % Détection contours par Canny
            '--- FILTRES FRÉQUENTIELS ---', ...
            '20. Transformée de Fourier', ...  % Transformée de Fourier
            '21. Filtre Passe-Bas', ...        % Filtre passe-bas fréquentiel
            '22. Filtre Passe-Haut', ...       % Filtre passe-haut fréquentiel
            '--- AUTRES FILTRES ---', ...
            '23. Filtre Personnalisé', ...     % Filtre personnalisé par utilisateur
            '24. Réappliquer dernier filtre'   % Réapplication du dernier filtre
        };

        % Label pour le menu des opérations
        lbl_op = uicontrol(control_panel, 'Style', 'text', 'String', 'Sélectionnez une opération:', ...
            'Units', 'normalized', 'Position', [0.05, 0.74, 0.9, 0.04], 'FontWeight', 'bold', ...
            'BackgroundColor', light_bg, 'ForegroundColor', primary_color);
        ui_elements.lbl_op = lbl_op;

        % Menu déroulant pour sélectionner les opérations
        op_popup = uicontrol(control_panel, 'Style', 'popupmenu', 'String', operations, ...
            'Units', 'normalized', 'Position', [0.05, 0.67, 0.9, 0.06], 'Value', 1, ...
            'BackgroundColor', 'white', 'FontWeight', 'bold', 'ForegroundColor', [0.2 0.2 0.2]);
        ui_elements.op_popup = op_popup;

        % Bouton pour appliquer l'opération sélectionnée
        btn_apply = uicontrol(control_panel, 'Style', 'pushbutton', 'String', 'Appliquer', ...
            'Units', 'normalized', 'Position', [0.05, 0.59, 0.9, 0.06], ...
            btn_style{:}, 'Callback', @(~,~) apply_operation(), ...
            'BackgroundColor', [1 0.95 0.8], 'FontWeight', 'bold', ...
            'tooltipstring', 'Appliquer l''opération sélectionnée');
        ui_elements.btn_apply = btn_apply;

        % Bouton pour réinitialiser l'image traitée
        btn_reset = uicontrol(control_panel, 'Style', 'pushbutton', 'String', 'Réinitialiser', ...
            'Units', 'normalized', 'Position', [0.05, 0.52, 0.9, 0.06], ...
            btn_style{:}, 'Callback', @(~,~) reset_images(), ...
            'BackgroundColor', [1 0.9 0.9], 'tooltipstring', 'Réinitialiser l''image traitée');
        ui_elements.btn_reset = btn_reset;

        % Bouton pour afficher l'aide
        btn_help = uicontrol(control_panel, 'Style', 'pushbutton', 'String', 'Aide', ...
            'Units', 'normalized', 'Position', [0.05, 0.45, 0.9, 0.06], ...
            btn_style{:}, 'Callback', @show_help, ...
            'BackgroundColor', [1 1 0.9], 'tooltipstring', 'Afficher l''aide');
        ui_elements.btn_help = btn_help;

        % ==================== PANEL D'INFORMATIONS ====================
        % Panneau pour afficher les informations de l'image
        info_panel = uipanel(control_panel, 'Title', 'INFORMATIONS', 'Units', 'normalized', ...
            'Position', [0.05, 0.05, 0.9, 0.35], 'BackgroundColor', light_bg, ...
            'ForegroundColor', primary_color, 'FontWeight', 'bold', ...
            'BorderType', 'line', 'BorderWidth', 1);
        ui_elements.info_panel = info_panel;

        % Texte pour afficher les informations de l'image
        info_text = uicontrol(info_panel, 'Style', 'text', 'String', 'Aucune image chargée', ...
            'Units', 'normalized', 'Position', [0.05, 0.1, 0.9, 0.8], ...
            'FontWeight', 'bold', 'Tag', 'info_text', 'HorizontalAlignment', 'left', ...
            'BackgroundColor', [1 1 1], 'ForegroundColor', [0.2 0.2 0.2]);
        ui_elements.info_text = info_text;

        % ==================== BARRE DE STATUT ====================
        % Barre de statut en bas de la fenêtre
        status_bar = uicontrol(parent, 'Style', 'text', 'String', 'Prêt', ...
            'Units', 'normalized', 'Position', [0.01, 0, 0.98, 0.02], ...
            'BackgroundColor', [0.9 0.95 1], 'ForegroundColor', [0.2 0.2 0.4], ...
            'FontSize', 9, 'HorizontalAlignment', 'left');
        ui_elements.status_bar = status_bar;
    end

    function resize_ui(~,~)
        % Fonction de redimensionnement de l'interface
        % Ajuste la taille de la police en fonction de la taille de la fenêtre
        fig_pos = get(gcf, 'Position'); % Obtenir la position de la figure
        base_font_size = max(10, min(14, fig_pos(3)/80)); % Taille de police adaptative
        fields = fieldnames(ui_elements); % Obtenir tous les champs de la structure UI

        % Appliquer la nouvelle taille de police à tous les éléments
        for i = 1:numel(fields)
            if isprop(ui_elements.(fields{i}), 'FontSize')
                set(ui_elements.(fields{i}), 'FontSize', base_font_size);
            end
        end

        % Mettre à jour la barre de statut
        set(ui_elements.status_bar, 'String', sprintf('Interface redimensionnée - %dx%d', fig_pos(3), fig_pos(4)));
    end

    function load_image()
        % Fonction pour charger une image depuis le disque
        set(ui_elements.status_bar, 'String', 'Chargement de l''image...');

        % Boîte de dialogue pour sélectionner un fichier image
        [filename, pathname] = uigetfile({'*.jpg;*.jpeg;*.png;*.bmp;*.tif;*.tiff', 'Images supportées (*.jpg, *.png, *.bmp, *.tif)'}, 'Choisir une image');

        % Si l'utilisateur annule la sélection
        if filename == 0
            set(ui_elements.status_bar, 'String', 'Prêt');
            return;
        end

        try
            % Lecture de l'image
            original_image = imread(fullfile(pathname, filename));
            processed_image = original_image; % Initialiser l'image traitée

            % Mise à jour de l'affichage
            display_images();
            update_image_info(filename);
            add_to_history(sprintf('Chargement: %s', filename));
            set(ui_elements.status_bar, 'String', sprintf('Image chargée: %s', filename));

            % Cacher les histogrammes au chargement initial
            set(ui_elements.hist_panel, 'Visible', 'off');
            set(ui_elements.ax_hist_original, 'Visible', 'off');
            set(ui_elements.ax_hist_processed, 'Visible', 'off');
            histogram_visible = false;

            % Configurer les interactions avec les images
            setup_image_interaction();

        catch e
            % Gestion des erreurs de chargement
            errordlg(['Erreur lors du chargement: ' e.message], 'Erreur');
            set(ui_elements.status_bar, 'String', 'Erreur de chargement');
        end
    end

    function save_image()
        % Fonction pour sauvegarder l'image traitée
        if isempty(processed_image)
            errordlg('Aucune image à sauvegarder!', 'Erreur');
            return;
        end

        set(ui_elements.status_bar, 'String', 'Sauvegarde de l''image...');

        % Boîte de dialogue pour choisir l'emplacement de sauvegarde
        [filename, pathname] = uiputfile({'*.png', 'PNG Image'; '*.jpg', 'JPEG Image'; '*.bmp', 'BMP Image'}, 'Sauvegarder l''image');

        % Si l'utilisateur annule
        if filename == 0
            set(ui_elements.status_bar, 'String', 'Prêt');
            return;
        end

        try
            % Écriture de l'image
            imwrite(processed_image, fullfile(pathname, filename));
            msgbox('Image sauvegardée avec succès!', 'Succès');
            add_to_history(sprintf('Sauvegarde: %s', filename));
            set(ui_elements.status_bar, 'String', sprintf('Image sauvegardée: %s', filename));
        catch e
            % Gestion des erreurs de sauvegarde
            errordlg(['Erreur lors de la sauvegarde: ' e.message], 'Erreur');
            set(ui_elements.status_bar, 'String', 'Erreur de sauvegarde');
        end
    end

    function display_images()
        % Fonction pour afficher les images originale et traitée
        if ~isempty(original_image)
            axes(ui_elements.ax_original);
            imshow(original_image);
        end

        if ~isempty(processed_image)
            axes(ui_elements.ax_processed);
            imshow(processed_image);
        end

        drawnow; % Force le rafraîchissement de l'affichage
    end

    function reset_images()
        % Fonction pour réinitialiser l'image traitée à l'originale
        if ~isempty(original_image)
            processed_image = original_image;
            display_images();

            % Cacher les histogrammes lors de la réinitialisation
            set(ui_elements.hist_panel, 'Visible', 'off');
            set(ui_elements.ax_hist_original, 'Visible', 'off');
            set(ui_elements.ax_hist_processed, 'Visible', 'off');
            histogram_visible = false;

            % Reconfigurer les interactions
            setup_image_interaction();

            add_to_history('Réinitialisation de l''image');
            set(ui_elements.status_bar, 'String', 'Image réinitialisée');
        else
            errordlg('Aucune image chargée!', 'Erreur');
        end
    end

    function apply_operation()
        % Fonction principale pour appliquer les opérations de traitement
        if isempty(original_image)
            errordlg('Veuillez charger une image d''abord!', 'Erreur');
            return;
        end

        % Récupération de l'opération sélectionnée
        operation = get(ui_elements.op_popup, 'Value');
        op_text = get(ui_elements.op_popup, 'String');
        selected_op = op_text{operation};

        set(ui_elements.status_bar, 'String', sprintf('Application de: %s', selected_op));

        try
            % Extraction du numéro d'opération
            op_num = str2double(regexp(selected_op, '\d+', 'match'));
            if isempty(op_num), return; end

            % Appel des fonctions de traitement selon la catégorie
            if op_num <= 11
                % Opérations de base
                processed_image = operations_base(original_image, processed_image, op_num, last_filter);
            elseif op_num <= 15
                % Filtres de lissage
                [processed_image, last_filter] = filtres_lissage(original_image, processed_image, op_num, last_filter);
            elseif op_num <= 19
                % Détection de contours
                processed_image = detection_contours(original_image, processed_image, op_num, last_filter);
            elseif op_num <= 22
                % Filtres fréquentiels
                processed_image = filtres_frequentiels(original_image, processed_image, op_num, last_filter);
            else
                % Autres filtres
                [processed_image, last_filter] = autres_filtres(original_image, processed_image, op_num, last_filter);
            end

            % Mise à jour de l'affichage
            display_images();

            % Afficher les histogrammes seulement si l'opération est "Histogramme"
            if op_num == 9
                set(ui_elements.hist_panel, 'Visible', 'on');
                update_histograms();
            else
                % Ne pas cacher les histogrammes pour les autres opérations
                if histogram_visible
                    update_histograms();
                end
            end

            % Mise à jour de l'historique et du statut
            add_to_history(selected_op);
            set(ui_elements.status_bar, 'String', sprintf('Opération terminée: %s', selected_op));

        catch e
            % Gestion des erreurs de traitement
            errordlg(['Erreur lors du traitement: ' e.message], 'Erreur');
            set(ui_elements.status_bar, 'String', 'Erreur de traitement');
        end
    end

    function update_histograms()
        % Fonction pour mettre à jour les histogrammes avec affichage amélioré
        if ~isempty(original_image)
            % Histogramme de l'image originale
            axes(ui_elements.ax_hist_original);
            cla;
            if size(original_image, 3) == 3
                % Histogramme couleur pour images RGB
                hold on;
                [counts_r, bins] = imhist(original_image(:,:,1));
                [counts_g, ~] = imhist(original_image(:,:,2));
                [counts_b, ~] = imhist(original_image(:,:,3));

                % Version compatible Octave (sans FaceAlpha)
                bar(bins, counts_r, 'FaceColor', [1 0.2 0.2], 'EdgeColor', 'none');
                bar(bins, counts_g, 'FaceColor', [0.2 1 0.2], 'EdgeColor', 'none');
                bar(bins, counts_b, 'FaceColor', [0.2 0.2 1], 'EdgeColor', 'none');
                hold off;
                legend('Rouge', 'Vert', 'Bleu', 'Location', 'northeast');

                % Calcul des statistiques pour l'image couleur
                stats_text = sprintf('Moyenne: R=%.1f G=%.1f B=%.1f\nÉcart-type: R=%.1f G=%.1f B=%.1f', ...
                    mean(double(original_image(:,:,1)(:))), mean(double(original_image(:,:,2)(:))), mean(double(original_image(:,:,3)(:))), ...
                    std(double(original_image(:,:,1)(:))), std(double(original_image(:,:,2)(:))), std(double(original_image(:,:,3)(:))));
            else
                % Histogramme niveaux de gris
                [counts, bins] = imhist(original_image);
                bar(bins, counts, 'FaceColor', [0.4 0.4 0.8], 'EdgeColor', 'none');

                % Calcul des statistiques pour l'image niveaux de gris
                mean_val = mean(double(original_image(:)));
                std_val = std(double(original_image(:)));
                stats_text = sprintf('Moyenne: %.1f\nÉcart-type: %.1f', mean_val, std_val);
            end

            title('Histogramme Original', 'FontWeight', 'bold', 'FontSize', 10);
            xlabel('Niveaux de gris');
            ylabel('Fréquence');
            xlim([0 255]);
            grid on;
            set(gca, 'Color', [0.98 0.98 0.98], 'GridColor', [0.9 0.9 0.9]);

            % Ajouter des statistiques
            text(0.02, 0.98, stats_text, ...
                'Units', 'normalized', 'VerticalAlignment', 'top', 'BackgroundColor', 'none', ...
                'FontSize', 8, 'Color', [0.3 0.3 0.3]);

            set(ui_elements.ax_hist_original, 'Visible', 'on');
        end

        if ~isempty(processed_image)
            % Histogramme de l'image traitée
            axes(ui_elements.ax_hist_processed);
            cla;
            if size(processed_image, 3) == 3
                % Histogramme couleur pour images RGB
                hold on;
                [counts_r, bins] = imhist(processed_image(:,:,1));
                [counts_g, ~] = imhist(processed_image(:,:,2));
                [counts_b, ~] = imhist(processed_image(:,:,3));

                % Version compatible Octave (sans FaceAlpha)
                bar(bins, counts_r, 'FaceColor', [1 0.2 0.2], 'EdgeColor', 'none');
                bar(bins, counts_g, 'FaceColor', [0.2 1 0.2], 'EdgeColor', 'none');
                bar(bins, counts_b, 'FaceColor', [0.2 0.2 1], 'EdgeColor', 'none');
                hold off;
                legend('Rouge', 'Vert', 'Bleu', 'Location', 'northeast');

                % Calcul des statistiques pour l'image couleur
                stats_text = sprintf('Moyenne: R=%.1f G=%.1f B=%.1f\nÉcart-type: R=%.1f G=%.1f B=%.1f', ...
                    mean(double(processed_image(:,:,1)(:))), mean(double(processed_image(:,:,2)(:))), mean(double(processed_image(:,:,3)(:))), ...
                    std(double(processed_image(:,:,1)(:))), std(double(processed_image(:,:,2)(:))), std(double(processed_image(:,:,3)(:))));
            else
                % Histogramme niveaux de gris
                [counts, bins] = imhist(processed_image);
                bar(bins, counts, 'FaceColor', [0.8 0.4 0.2], 'EdgeColor', 'none');

                % Calcul des statistiques pour l'image niveaux de gris
                mean_val = mean(double(processed_image(:)));
                std_val = std(double(processed_image(:)));
                stats_text = sprintf('Moyenne: %.1f\nÉcart-type: %.1f', mean_val, std_val);
            end

            title('Histogramme Traité', 'FontWeight', 'bold', 'FontSize', 10);
            xlabel('Niveaux de gris');
            ylabel('Fréquence');
            xlim([0 255]);
            grid on;
            set(gca, 'Color', [0.98 0.98 0.98], 'GridColor', [0.9 0.9 0.9]);

            % Ajouter des statistiques
            text(0.02, 0.98, stats_text, ...
                'Units', 'normalized', 'VerticalAlignment', 'top', 'BackgroundColor', 'none', ...
                'FontSize', 8, 'Color', [0.3 0.3 0.3]);

            set(ui_elements.ax_hist_processed, 'Visible', 'on');
        end

        histogram_visible = true;
        drawnow;
    end

    function update_image_info(filename)
        % Fonction pour mettre à jour les informations de l'image
        info_str = sprintf('Nom: %s\n', filename);
        info_str = [info_str sprintf('Dimensions: %d x %d\n', size(original_image, 1), size(original_image, 2))];
        info_str = [info_str sprintf('Canaux: %d\n', size(original_image, 3))];
        info_str = [info_str sprintf('Type: %s\n', class(original_image))];

        % Calculer la taille mémoire approximative
        bytes_per_pixel = 1; % Par défaut pour uint8
        if isa(original_image, 'uint16')
            bytes_per_pixel = 2;
        elseif isa(original_image, 'single')
            bytes_per_pixel = 4;
        elseif isa(original_image, 'double')
            bytes_per_pixel = 8;
        end

        mem_size = numel(original_image) * bytes_per_pixel;
        if mem_size < 1024
            mem_str = sprintf('%d octets', mem_size);
        elseif mem_size < 1024^2
            mem_str = sprintf('%.2f Ko', mem_size/1024);
        else
            mem_str = sprintf('%.2f Mo', mem_size/(1024^2));
        end

        info_str = [info_str sprintf('Mémoire: %s', mem_str)];
        set(ui_elements.info_text, 'String', info_str);
    end

    function add_to_history(action)
        % Fonction pour ajouter une action à l'historique
        timestamp = datestr(now, 'HH:MM:SS');
        history_list{end+1} = sprintf('[%s] %s', timestamp, action);
        set(ui_elements.history_listbox, 'String', history_list);
        set(ui_elements.history_listbox, 'Value', length(history_list)); % Sélectionner la dernière entrée
    end

    function show_help(~,~)
        % Fonction pour afficher l'aide
        help_text = {
            'PROCESSEUR D''IMAGE OCTAVE - AIDE';
            '';
            'FONCTIONNALITÉS:';
            '1. Charger une image depuis le disque';
            '2. Appliquer divers traitements d''image';
            '3. Sauvegarder l''image traitée';
            '4. Visualiser les histogrammes';
            '5. Historique des actions';
            '';
            'RACCOURCIS:';
            '- Double-clic sur l''image pour zoomer';
            '- Clic droit pour les options contextuelles';
            '';
            'OPÉRATIONS DISPONIBLES:';
            '- Niveau de gris: Conversion RGB vers niveaux de gris';
            '- Rotation: Rotation d''image avec angle personnalisé';
            '- Redimensionnement: Changer la taille de l''image';
            '- Découpage: Sélectionner une région d''intérêt';
            '- Canaux: Extraire les canaux rouge, vert ou bleu';
            '- Négatif: Inverser les couleurs de l''image';
            '- Ajustement de contraste: Améliorer la dynamique de l''image';
            '- Filtres de lissage: Gaussien, moyenneur, médian, bilatéral';
            '- Détection de contours: Laplacien, Sobel, Prewitt, Canny';
            '- Filtres fréquentiels: Transformée de Fourier, passe-bas, passe-haut';
            '';
            'CONSEILS:';
            '- Utilisez l''historique pour suivre vos actions';
            '- Les histogrammes aident à analyser la distribution des couleurs';
            '- Sauvegardez régulièrement votre travail';
            '- Utilisez le zoom pour examiner les détails';
            '';
            'DÉVELOPPÉ AVEC OCTAVE'
        };

        helpdlg(help_text, 'Aide - Processeur d''Image');
    end

    function setup_image_interaction()
        % Fonction pour configurer les interactions avec les images
        if ~isempty(ui_elements.ax_original) && ishandle(ui_elements.ax_original)
            set(ui_elements.ax_original, 'ButtonDownFcn', @image_click_handler);
        end
        if ~isempty(ui_elements.ax_processed) && ishandle(ui_elements.ax_processed)
            set(ui_elements.ax_processed, 'ButtonDownFcn', @image_click_handler);
        end
    end

    function image_click_handler(src, event)
        % Gestionnaire des clics sur les images
        persistent lastClickTime;
        persistent clickCount;

        if isempty(lastClickTime)
            lastClickTime = 0;
            clickCount = 0;
        end

        currentTime = toc;

        % Détection du double-clic (dans un intervalle de 0.5 seconde)
        if currentTime - lastClickTime < 0.5
            clickCount = clickCount + 1;
        else
            clickCount = 1;
        end

        lastClickTime = currentTime;

        % Récupérer le type de clic
        mouseButton = get(gcf, 'SelectionType');

        if clickCount == 2 % Double-clic
            % Zoom sur l'image
            if src == ui_elements.ax_original
                zoom_image(original_image, 'Image Originale');
            else
                zoom_image(processed_image, 'Image Traitée');
            end
        elseif strcmp(mouseButton, 'alt') % Clic droit
            % Menu contextuel
            show_context_menu(src);
        end
    end

    function zoom_image(img, title_str)
        % Fonction pour zoomer sur une image
        if isempty(img)
            return;
        end

        fig_zoom = figure('Name', ['Zoom - ' title_str], 'NumberTitle', 'off', ...
            'Position', [100, 100, 800, 600], 'MenuBar', 'none');

        ax_zoom = axes('Parent', fig_zoom);
        imshow(img, 'Parent', ax_zoom);
        title(ax_zoom, title_str, 'FontSize', 12, 'FontWeight', 'bold');

        % Ajouter des outils de zoom
        zoom on;
        pan on;

        % Bouton pour réinitialiser la vue
        uicontrol(fig_zoom, 'Style', 'pushbutton', 'String', 'Réinitialiser Zoom', ...
            'Position', [10, 10, 120, 30], 'Callback', @(~,~) reset_zoom(ax_zoom, img));

        % Informations sur l'image
        info_str = sprintf('Dimensions: %d x %d\nCanaux: %d', ...
            size(img, 1), size(img, 2), size(img, 3));
        uicontrol(fig_zoom, 'Style', 'text', 'String', info_str, ...
            'Position', [140, 10, 200, 30], 'HorizontalAlignment', 'left', ...
            'BackgroundColor', [0.9 0.9 0.9]);
    end

    function reset_zoom(ax, img)
        % Réinitialiser la vue de zoom
        axes(ax);
        imshow(img);
    end

    function show_context_menu(src)
        % Menu contextuel pour les images
        if isempty(original_image) && src == ui_elements.ax_original
            return;
        end
        if isempty(processed_image) && src == ui_elements.ax_processed
            return;
        end

        % Créer le menu contextuel
        cmenu = uicontextmenu;

        % Éléments du menu
        if src == ui_elements.ax_original
            img_to_use = original_image;
            img_title = 'Originale';
        else
            img_to_use = processed_image;
            img_title = 'Traitée';
        end

        uimenu(cmenu, 'Label', ['Zoom sur ' img_title], ...
            'Callback', @(~,~) zoom_image(img_to_use, ['Image ' img_title]));

        uimenu(cmenu, 'Label', ['Afficher histogramme ' img_title], ...
            'Callback', @(~,~) show_single_histogram(img_to_use, ['Histogramme ' img_title]));

        uimenu(cmenu, 'Label', 'Copier les informations', ...
            'Callback', @(~,~) copy_image_info(img_to_use));

        uimenu(cmenu, 'Label', 'Exporter vers nouvelle fenêtre', ...
            'Callback', @(~,~) export_to_new_window(img_to_use, ['Image ' img_title]));

        % Associer le menu contextuel à l'axe
        set(src, 'UIContextMenu', cmenu);
    end

    function show_single_histogram(img, title_str)
        % Afficher l'histogramme d'une seule image
        fig_hist = figure('Name', title_str, 'NumberTitle', 'off', ...
            'Position', [150, 150, 600, 400]);

        if size(img, 3) == 3
            % Image couleur
            subplot(2,1,1);
            imshow(img);
            title('Image', 'FontSize', 10);

            subplot(2,1,2);
            hold on;
            [counts_r, bins] = imhist(img(:,:,1));
            [counts_g, ~] = imhist(img(:,:,2));
            [counts_b, ~] = imhist(img(:,:,3));

            plot(bins, counts_r, 'r', 'LineWidth', 2);
            plot(bins, counts_g, 'g', 'LineWidth', 2);
            plot(bins, counts_b, 'b', 'LineWidth', 2);
            hold off;
            legend('Rouge', 'Vert', 'Bleu');
            title('Histogramme Couleur', 'FontSize', 10);
            xlabel('Niveaux de gris');
            ylabel('Fréquence');
            grid on;
        else
            % Image niveaux de gris
            subplot(1,2,1);
            imshow(img);
            title('Image', 'FontSize', 10);

            subplot(1,2,2);
            imhist(img);
            title('Histogramme Niveaux de Gris', 'FontSize', 10);
            grid on;
        end
    end

    function copy_image_info(img)
        % Copier les informations de l'image dans le presse-papier
        info_str = sprintf('Dimensions: %d x %d\nCanaux: %d\nType: %s', ...
            size(img, 1), size(img, 2), size(img, 3), class(img));

        % Pour Octave, on affiche juste les informations
        msgbox(info_str, 'Informations Image', 'none');
        fprintf('Informations image:\n%s\n', info_str);
    end

    function export_to_new_window(img, title_str)
        % Exporter l'image vers une nouvelle fenêtre
        fig_export = figure('Name', title_str, 'NumberTitle', 'off', ...
            'Position', [200, 200, size(img, 2), size(img, 1) + 100]);

        ax_export = axes('Parent', fig_export);
        imshow(img, 'Parent', ax_export);
        title(ax_export, title_str, 'FontSize', 12, 'FontWeight', 'bold');

        % Bouton de sauvegarde
        uicontrol(fig_export, 'Style', 'pushbutton', 'String', 'Sauvegarder', ...
            'Position', [10, 10, 80, 30], ...
            'Callback', @(~,~) save_single_image(img));
    end

    function save_single_image(img)
        % Sauvegarder une image individuelle
        [filename, pathname] = uiputfile({'*.png', 'PNG Image'; '*.jpg', 'JPEG Image'; '*.bmp', 'BMP Image'}, ...
            'Sauvegarder l''image');

        if filename ~= 0
            try
                imwrite(img, fullfile(pathname, filename));
                msgbox('Image sauvegardée avec succès!', 'Succès');
            catch e
                errordlg(['Erreur lors de la sauvegarde: ' e.message], 'Erreur');
            end
        end
    end

    % ==============================================
    % FONCTIONS DE TRAITEMENT D'IMAGE
    % ==============================================

    function [result, filter] = operations_base(orig_img, proc_img, op_num, last_filter)
        % Fonction pour les opérations de base
        result = proc_img; % Par défaut, retourner l'image inchangée

        switch op_num
            case 1 % Niveau de gris
                result = niveau_de_gris(proc_img);
                filter = [];

            case 2 % Rotation
                % Demander l'angle de rotation
                prompt = {'Entrez l''angle de rotation (degrés):'};
                dlg_title = 'Rotation';
                num_lines = 1;
                default_ans = {'45'};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    angle = str2double(answer{1});
                    result = rotation(proc_img, angle);
                end
                filter = [];

            case 3 % Redimensionnement
                % Demander les nouvelles dimensions
                prompt = {'Nouvelle largeur:', 'Nouvelle hauteur:'};
                dlg_title = 'Redimensionnement';
                num_lines = 1;
                default_ans = {num2str(size(proc_img, 2)), num2str(size(proc_img, 1))};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    new_width = str2double(answer{1});
                    new_height = str2double(answer{2});
                    result = redimensionnement(proc_img, new_width, new_height);
                end
                filter = [];

            case 4 % Reflexion
                % Demander l'axe de réflexion
                choice = questdlg('Choisissez l''axe de réflexion:', 'Réflexion', ...
                    'Horizontal', 'Vertical', 'Horizontal');

                if ~isempty(choice)
                    result = reflexion(proc_img, choice);
                end
                filter = [];

            case 5 % Découpage
                % Alternative à imrect - demander les coordonnées manuellement
                prompt = {'X (colonne départ):', 'Y (ligne départ):', 'Largeur:', 'Hauteur:'};
                dlg_title = 'Découpage - Sélectionnez la région';
                num_lines = 1;
                default_ans = {'1', '1', num2str(size(proc_img, 2)), num2str(size(proc_img, 1))};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    x = str2double(answer{1});
                    y = str2double(answer{2});
                    largeur = str2double(answer{3});
                    hauteur = str2double(answer{4});
                    position = [x, y, largeur, hauteur];
                    result = decoupage(proc_img, position);
                end
                filter = [];

            case 6 % Canal Rouge
                result = canal_rouge(proc_img);
                filter = [];

            case 7 % Canal Vert
                result = canal_vert(proc_img);
                filter = [];

            case 8 % Canal Bleu
                result = canal_bleu(proc_img);
                filter = [];

            case 9 % Histogramme
                % Ne modifie pas l'image, mais affiche l'histogramme
                result = proc_img;
                filter = [];

            case 10 % Négatif
                result = negatif(proc_img);
                filter = [];

            case 11 % Ajuster Contraste
                % Demander les limites de contraste
                prompt = {'Limite inférieure (0-1):', 'Limite supérieure (0-1):'};
                dlg_title = 'Ajustement de contraste';
                num_lines = 1;
                default_ans = {'0.1', '0.9'};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    low_in = str2double(answer{1});
                    high_in = str2double(answer{2});
                    result = ajuster_contraste(proc_img, low_in, high_in);
                end
                filter = [];

            otherwise
                result = proc_img;
                filter = last_filter;
        end
    end

    function [result, filter] = filtres_lissage(orig_img, proc_img, op_num, last_filter)
        % Fonction pour les filtres de lissage
        result = proc_img; % Par défaut, retourner l'image inchangée

        switch op_num
            case 12 % Filtre Gaussien
                % Demander la taille du noyau et sigma
                prompt = {'Taille du noyau (impair):', 'Sigma (écart type):'};
                dlg_title = 'Filtre Gaussien';
                num_lines = 1;
                default_ans = {'5', '1.0'};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    kernel_size = str2double(answer{1});
                    sigma = str2double(answer{2});
                    result = filtre_gaussien(proc_img, kernel_size, sigma);
                    filter = struct('type', 'gaussien', 'size', kernel_size, 'sigma', sigma);
                else
                    filter = last_filter;
                end

            case 13 % Filtre Moyenneur
                % Demander la taille du noyau
                prompt = {'Taille du noyau (impair):'};
                dlg_title = 'Filtre Moyenneur';
                num_lines = 1;
                default_ans = {'3'};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    kernel_size = str2double(answer{1});
                    result = filtre_moyenneur(proc_img, kernel_size);
                    filter = struct('type', 'moyenneur', 'size', kernel_size);
                else
                    filter = last_filter;
                end

            case 14 % Filtre Médian
                % Demander la taille du noyau
                prompt = {'Taille du noyau (impair):'};
                dlg_title = 'Filtre Médian';
                num_lines = 1;
                default_ans = {'3'};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    kernel_size = str2double(answer{1});
                    result = filtre_median(proc_img, kernel_size);
                    filter = struct('type', 'median', 'size', kernel_size);
                else
                    filter = last_filter;
                end

            case 15 % Filtre Bilatéral
                % Demander les paramètres
                prompt = {'Diamètre spatial:', 'Sigma spatial:', 'Sigma d''intensité:'};
                dlg_title = 'Filtre Bilatéral';
                num_lines = 1;
                default_ans = {'5', '3.0', '0.1'};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    d = str2double(answer{1});
                    sigma_space = str2double(answer{2});
                    sigma_intensity = str2double(answer{3});
                    result = filtre_bilateral(proc_img, d, sigma_space, sigma_intensity);
                    filter = struct('type', 'bilateral', 'd', d, 'sigma_space', sigma_space, 'sigma_intensity', sigma_intensity);
                else
                    filter = last_filter;
                end

            otherwise
                result = proc_img;
                filter = last_filter;
        end
    end

    function result = detection_contours(orig_img, proc_img, op_num, last_filter)
        % Fonction pour la détection de contours
        result = proc_img; % Par défaut, retourner l'image inchangée

        switch op_num
            case 16 % Filtre Laplacien
                result = filtre_laplacien(proc_img);

            case 17 % Filtre Sobel
                result = filtre_sobel(proc_img);

            case 18 % Filtre Prewitt
                result = filtre_prewitt(proc_img);

            case 19 % Filtre Canny
                % Demander les seuils
                prompt = {'Seuil bas:', 'Seuil haut:'};
                dlg_title = 'Filtre Canny';
                num_lines = 1;
                default_ans = {'0.1', '0.3'};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    low_thresh = str2double(answer{1});
                    high_thresh = str2double(answer{2});
                    result = filtre_canny(proc_img, low_thresh, high_thresh);
                end

            otherwise
                result = proc_img;
        end
    end

    function result = filtres_frequentiels(orig_img, proc_img, op_num, last_filter)
        % Fonction pour les filtres fréquentiels
        result = proc_img; % Par défaut, retourner l'image inchangée

        switch op_num
            case 20 % Transformée de Fourier
                result = transformee_fourier(proc_img);

            case 21 % Filtre Passe-Bas
                % Demander le rayon de coupure
                prompt = {'Rayon de coupure (0-1):'};
                dlg_title = 'Filtre Passe-Bas';
                num_lines = 1;
                default_ans = {'0.3'};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    cutoff = str2double(answer{1});
                    result = filtre_passe_bas(proc_img, cutoff);
                end

            case 22 % Filtre Passe-Haut
                % Demander le rayon de coupure
                prompt = {'Rayon de coupure (0-1):'};
                dlg_title = 'Filtre Passe-Haut';
                num_lines = 1;
                default_ans = {'0.1'};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    cutoff = str2double(answer{1});
                    result = filtre_passe_haut(proc_img, cutoff);
                end

            otherwise
                result = proc_img;
        end
    end

    function [result, filter] = autres_filtres(orig_img, proc_img, op_num, last_filter)
        % Fonction pour les autres filtres
        result = proc_img; % Par défaut, retourner l'image inchangée

        switch op_num
            case 23 % Filtre Personnalisé
                % Demander la matrice de convolution
                prompt = {'Entrez la matrice de convolution (ex: [0 1 0; 1 -4 1; 0 1 0]):'};
                dlg_title = 'Filtre Personnalisé';
                num_lines = 3;
                default_ans = {'[0 1 0; 1 -4 1; 0 1 0]'};
                answer = inputdlg(prompt, dlg_title, num_lines, default_ans);

                if ~isempty(answer)
                    try
                        custom_filter = str2num(answer{1}); %#ok<ST2NM>
                        result = imfilter(proc_img, custom_filter, 'replicate');
                        filter = struct('type', 'custom', 'matrix', custom_filter);
                    catch
                        errordlg('Format de matrice invalide!', 'Erreur');
                        filter = last_filter;
                    end
                else
                    filter = last_filter;
                end

            case 24 % Réappliquer dernier filtre
                if ~isempty(last_filter)
                    switch last_filter.type
                        case 'gaussien'
                            result = filtre_gaussien(proc_img, last_filter.size, last_filter.sigma);
                        case 'moyenneur'
                            result = filtre_moyenneur(proc_img, last_filter.size);
                        case 'median'
                            result = filtre_median(proc_img, last_filter.size);
                        case 'bilateral'
                            result = filtre_bilateral(proc_img, last_filter.d, last_filter.sigma_space, last_filter.sigma_intensity);
                        case 'custom'
                            result = imfilter(proc_img, last_filter.matrix, 'replicate');
                    end
                else
                    msgbox('Aucun filtre à réappliquer!', 'Information');
                end
                filter = last_filter;

            otherwise
                result = proc_img;
                filter = last_filter;
        end
    end

    % ==============================================
    % FIN DE LA FONCTION PRINCIPALE
    % ==============================================
end
