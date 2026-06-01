function gui_calculator()
    % Initialize Figure (Large enough for 3 sets of limits)
    fig = figure('Units', 'inches', 'Position', [2, 0.5, 4, 8], ...
        'MenuBar', 'none', 'Name', 'Pro Math Solver', ...
        'NumberTitle', 'off', 'Resize', 'off', 'Color', [0.67 0.94 0.82]);

    % --- UI COMPONENTS ---
    uicontrol('Style', 'text', 'String', 'CHOOSE METHOD:', 'Units', 'normalized', ...
        'Position', [0.05 0.96 0.9 0.02], 'FontWeight', 'bold', 'BackgroundColor', [0.67 0.94 0.82]);
    
    method_pop = uicontrol('Style', 'popupmenu', 'Units', 'normalized', ...
        'Position', [0.05 0.92 0.9 0.04], 'FontSize', 10, 'String', ...
        {'Differential Calculus', 'Integral (Indefinite)', 'Definite Integral', 'Laplace Transform', 'Inverse Laplace', 'Bisection Method', 'Secant Method'}, ...
        'Callback', @toggle_limits);

    uicontrol('Style', 'text', 'String', 'ENTER EQUATION:', 'Units', 'normalized', ...
        'Position', [0.05 0.89 0.9 0.02], 'HorizontalAlignment', 'left', 'BackgroundColor', [0.67 0.94 0.82]);
    
    input_box = uicontrol('Style', 'edit', 'Units', 'normalized', ...
        'Position', [0.05 0.78 0.9 0.11], 'Max', 2, 'FontSize', 11, 'HorizontalAlignment', 'left');

    % --- TRIPLE INTEGRAL LIMITS PANEL ---
    limit_panel = uipanel('Visible', 'off', 'Units', 'normalized', ...
        'Position', [0.05 0.64 0.9 0.13], 'BackgroundColor', [0.85 1 0.9], 'Title', 'Integration Limits (use commas for Triple)');
    
    uicontrol('Parent', limit_panel, 'Style', 'text', 'String', 'Lower (x,y,z):', 'Units', 'normalized', ...
        'Position', [0.05 0.6 0.4 0.3], 'BackgroundColor', [0.85 1 0.9]);
    lower_box = uicontrol('Parent', limit_panel, 'Style', 'edit', 'Units', 'normalized', ...
        'Position', [0.5 0.6 0.45 0.3], 'String', '0');
    
    uicontrol('Parent', limit_panel, 'Style', 'text', 'String', 'Upper (x,y,z):', 'Units', 'normalized', ...
        'Position', [0.05 0.1 0.4 0.3], 'BackgroundColor', [0.85 1 0.9]);
    upper_box = uicontrol('Parent', limit_panel, 'Style', 'edit', 'Units', 'normalized', ...
        'Position', [0.5 0.1 0.45 0.3], 'String', '1');

    % --- MATH HELPER BUTTONS ---
    uicontrol('Style', 'pushbutton', 'String', 'n/d', 'Units', 'normalized', ...
        'Position', [0.05 0.59 0.2 0.04], 'Callback', @(s,e)insert_text('( )/( )'));
    uicontrol('Style', 'pushbutton', 'String', 'sqrt', 'Units', 'normalized', ...
        'Position', [0.27 0.59 0.2 0.04], 'Callback', @(s,e)insert_text('sqrt( )'));
    uicontrol('Style', 'pushbutton', 'String', 'cbrt', 'Units', 'normalized', ...
        'Position', [0.50 0.59 0.2 0.04], 'Callback', @(s,e)insert_text('nthroot( , 3)'));
    uicontrol('Style', 'pushbutton', 'String', 'n-root', 'Units', 'normalized', ...
        'Position', [0.73 0.59 0.2 0.04], 'Callback', @(s,e)insert_text('nthroot( , n)'));

    uicontrol('Style', 'text', 'String', 'ANSWER:', 'Units', 'normalized', ...
        'Position', [0.05 0.54 0.9 0.02], 'HorizontalAlignment', 'left', 'BackgroundColor', [0.67 0.94 0.82]);
    
    output_box = uicontrol('Style', 'edit', 'Units', 'normalized', ...
        'Position', [0.05 0.33 0.9 0.20], 'Max', 10, 'Enable', 'inactive', 'FontSize', 10, ...
        'BackgroundColor', [1 1 1], 'ForegroundColor', [0 0 0.5], 'FontWeight', 'bold');

    btn_solve = uicontrol('Style', 'pushbutton', 'String', 'SOLVE', 'Units', 'normalized', ...
        'Position', [0.05 0.24 0.9 0.07], 'BackgroundColor', [0 0.44 0.74], 'ForegroundColor', [1 1 1], ...
        'FontWeight', 'bold', 'FontSize', 12, 'Callback', @calculate_callback);

    % --- CONTINUE SECTION ---
    cont_panel = uipanel('Title', '', 'Units', 'normalized', ...
        'Position', [0.03 0.02 0.94 0.20], 'BackgroundColor', [0.85 0.9 1], 'BorderType', 'line');

    uicontrol('Parent', cont_panel, 'Style', 'text', 'String', 'DO YOU WANT TO CONTINUE?', ...
        'Units', 'normalized', 'Position', [0.05 0.7 0.9 0.2], ...
        'BackgroundColor', [0.85 0.9 1], 'FontWeight', 'bold', 'FontSize', 11, 'ForegroundColor', [0 0 0]);

    btn_yes = uicontrol('Parent', cont_panel, 'Style', 'pushbutton', 'String', 'YES', ...
        'Units', 'normalized', 'Position', [0.05 0.15 0.42 0.45], 'Enable', 'off', ...
        'BackgroundColor', [0.2 0.7 0.2], 'ForegroundColor', [0 0 0], 'FontWeight', 'bold', 'FontSize', 14, 'Callback', @continue_yes);

    btn_no = uicontrol('Parent', cont_panel, 'Style', 'pushbutton', 'String', 'NO', ...
        'Units', 'normalized', 'Position', [0.53 0.15 0.42 0.45], 'Enable', 'off', ...
        'BackgroundColor', [0.8 0.2 0.2], 'ForegroundColor', [0 0 0], 'FontWeight', 'bold', 'FontSize', 14, 'Callback', @continue_no);

    % --- HELPERS ---
    function toggle_limits(~, ~)
        if method_pop.Value == 3, set(limit_panel, 'Visible', 'on'); else set(limit_panel, 'Visible', 'off'); end
    end

    function insert_text(txt)
        play_sound('solve_click');
        input_box.String = [input_box.String, txt];
    end

    function play_sound(type)
        try
            Fs = 8000; 
            switch type
                case 'solve_click', t = 0:1/Fs:0.06; y = sin(2*pi*1200*t).*exp(-30*t);
                case 'yes_click', t = 0:1/Fs:0.12; y = sin(2*pi*linspace(500,1000,length(t)).*t);
                case 'no_click', t = 0:1/Fs:0.12; y = sin(2*pi*linspace(1000,500,length(t)).*t);
                case 'success', t = 0:1/Fs:0.2; y = [sin(2*pi*800*t(1:end/2)) sin(2*pi*1100*t(1:end/2))];
                case 'enkkkk', t = 0:1/Fs:0.4; y = (square(2*pi*100*t) + rand(1,length(t))*0.6);
            end
            sound(y*0.15, Fs);
        catch, beep; end
    end

    % --- CORE LOGIC ---
    function calculate_callback(~, ~)
        try
            play_sound('solve_click');
            raw_input = strtrim(input_box.String);
            if isempty(raw_input), error('Please enter an equation'); end
            
            % Strip dx/dy/dz and fix math
            d_list = regexp(raw_input, 'd[xyz]', 'match');
            clean_math = regexprep(raw_input, 'd[xyz]', ''); 
            clean_math = regexprep(clean_math, '(\d)([a-zA-Z])', '$1*$2'); 
            
            if ~isempty(strfind(clean_math, '='))
                parts_eq = strsplit(clean_math, '=');
                clean_math = ['(' parts_eq{1} ') - (' parts_eq{2} ')'];
            end

            method = method_pop.Value;
            S = sym(clean_math);
            
            % Build variables
            if ~isempty(d_list)
                target_vars = [];
                for i = 1:length(d_list), target_vars = [target_vars, sym(d_list{i}(2))]; end
            else
                v_found = symvar(S);
                if isempty(v_found), target_vars = sym('x'); else target_vars = v_found(1); end
            end

            switch method
                case 1 % Diff
                    res_sym = S;
                    for i = 1:length(target_vars), res_sym = diff(res_sym, target_vars(i)); end
                case 2 % Indefinite
                    res_sym = S;
                    for i = 1:length(target_vars), res_sym = int(res_sym, target_vars(i)); end
                case 3 % Definite (Triple Ready)
                    low_vals = strsplit(lower_box.String, ',');
                    high_vals = strsplit(upper_box.String, ',');
                    res_sym = S;
                    for i = 1:length(target_vars)
                        L = sym(strtrim(low_vals{min(i, length(low_vals))}));
                        H = sym(strtrim(high_vals{min(i, length(high_vals))}));
                        res_sym = int(res_sym, target_vars(i), L, H);
                    end
                case 4 % Laplace
                    res_sym = laplace(S, sym('t'), sym('s'));
                case 5 % Inv Laplace
                    res_sym = ilaplace(S, sym('s'), sym('t'));
                case {6, 7} % Numerical
                    parts_n = strsplit(clean_math, ',');
                    f = matlabFunction(S, 'Vars', target_vars(1));
                    v1 = str2double(parts_n{2}); v2 = str2double(parts_n{3}); tol = 1e-6;
                    if method == 6
                        if f(v1)*f(v2) > 0, error('No sign change'); end
                        for i=1:100, m=(v1+v2)/2; if abs(f(m))<tol, break; end
                            if f(v1)*f(m)<0, v2=m; else v1=m; end
                        end
                        final_res = sprintf('Root: %.6f', m);
                    else
                        for i=1:100, v_n = v2-f(v2)*(v2-v1)/(f(v2)-f(v1));
                            if abs(v_n-v2)<tol, break; end; v1=v2; v2=v_n;
                        end
                        final_res = sprintf('Root: %.6f', v2);
                    end
            end
            
            if method <= 5
                res_sym = simplify(res_sym, 'Steps', 10); 
                final_res = char(res_sym);
                if method == 2, final_res = [final_res ' + C']; end
                v_str = '';
                for i = 1:length(target_vars), v_str = [v_str, char(target_vars(i)), ' ']; end
                final_res = [final_res, '  [Vars: ', v_str, ']'];
            end
            
            output_box.String = final_res;
            play_sound('success');
            set([btn_yes, btn_no], 'Enable', 'on');
            set([btn_solve, method_pop], 'Enable', 'off');
        catch ME
            play_sound('enkkkk');
            output_box.String = ['ERROR: ' ME.message];
        end
    end

    function continue_yes(~, ~)
        play_sound('yes_click');
        input_box.String = ''; output_box.String = '';
        set([btn_yes, btn_no], 'Enable', 'off');
        set(btn_solve, 'Enable', 'on');
    end

    function continue_no(~, ~)
        play_sound('no_click');
        input_box.String = ''; output_box.String = '';
        method_pop.Value = 1; set(limit_panel, 'Visible', 'off');
        set([btn_yes, btn_no], 'Enable', 'off');
        set([btn_solve, method_pop], 'Enable', 'on');
    end
end