function h = showmesh(node, elem, options)
% SHOWMESH Interactive 2D polygonal mesh viewer for VEM.
%
% INPUTS:
%   node    - N x 2 nodal coordinates
%   elem    - Element connectivity (cell or matrix)
%   options - Optional plotting parameters
%
% OUTPUT:
%   h       - Patch graphics handle

%% 1. Default options

if nargin < 3 || isempty(options)
    options = struct();
end

default.facecolor = [0.85, 0.90, 0.95];
default.edgecolor = [0.15, 0.15, 0.15];
default.FaceAlpha = 1.0;
default.LineWidth = 0.8;
default.showNode  = false;
default.nodeLabel = false;
default.elemLabel = false;
default.fontSize  = 10;
default.nodeSize  = 12;

names = fieldnames(default);

for i = 1:numel(names)
    name = names{i};
    if ~isfield(options,name)
        options.(name) = default.(name);
    end
end

%% 2. Mesh connectivity

if size(node,2) ~= 2
    error('Only 2D meshes are supported.');
end

if iscell(elem)

    elem = cellfun(@(v) v(:).',elem(:), ...
                  'UniformOutput',false);

    maxNV = max(cellfun(@numel,elem));

    faces = NaN(numel(elem),maxNV);

    for e = 1:numel(elem)
        faces(e,1:numel(elem{e})) = elem{e};
    end

else

    faces = double(elem);
    faces(faces == 0) = NaN;

end

nNode = size(node,1);
nElem = size(faces,1);

%% 3. Create figure and axes

fig = figure( ...
    'Name','VEM Mesh Viewer', ...
    'NumberTitle','off', ...
    'Color','w', ...
    'Position',[200,150,1000,650]);

ax = axes( ...
    'Parent',fig, ...
    'Units','normalized', ...
    'Position',[0.05,0.08,0.69,0.86]);

hold(ax,'on');

%% 4. Plot polygonal mesh

h = patch( ...
    'Parent',ax, ...
    'Faces',faces, ...
    'Vertices',node, ...
    'FaceColor',options.facecolor, ...
    'EdgeColor',options.edgecolor, ...
    'FaceAlpha',options.FaceAlpha, ...
    'LineWidth',options.LineWidth);

%% 5. Create nodal markers

hNode = scatter(ax,node(:,1),node(:,2), ...
    options.nodeSize,'k','filled');

%% 6. Create node numbers

hNodeLabel = gobjects(nNode,1);

for i = 1:nNode

    hNodeLabel(i) = text(ax, ...
        node(i,1),node(i,2), ...
        sprintf(' %d',i), ...
        'Color',[0.8,0.1,0.1], ...
        'FontSize',options.fontSize, ...
        'VerticalAlignment','bottom');

end

%% 7. Create element numbers

hElemLabel = gobjects(nElem,1);

for e = 1:nElem

    index = faces(e,~isnan(faces(e,:)));
    coord = node(index,:);

    % Polygon centroid
    pgon = polyshape(coord(:,1),coord(:,2), ...
                     'Simplify',false);

    [xc,yc] = centroid(pgon);

    hElemLabel(e) = text(ax,xc,yc, ...
        num2str(e), ...
        'Color',[0.1,0.2,0.8], ...
        'FontSize',options.fontSize, ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','middle');

end

%% 8. Initial visibility

set(hNode,'Visible',onoff(options.showNode));

set(hNodeLabel,'Visible', ...
    onoff(options.nodeLabel));

set(hElemLabel,'Visible', ...
    onoff(options.elemLabel));

axis(ax,'equal');
axis(ax,'tight');
axis(ax,'off');
view(ax,2);

%% 9. Create control panel

panel = uipanel( ...
    'Parent',fig, ...
    'Title','Display Options', ...
    'FontSize',11, ...
    'BackgroundColor',[0.96,0.96,0.96], ...
    'Units','normalized', ...
    'Position',[0.77,0.05,0.22,0.90]);

%% 10. Checkboxes

cbNode = addCheckbox('Show nodes', ...
    0.91,options.showNode, ...
    @(src,~) set(hNode,'Visible', ...
    onoff(src.Value)));

cbNodeLabel = addCheckbox('Node numbers', ...
    0.84,options.nodeLabel, ...
    @(src,~) set(hNodeLabel,'Visible', ...
    onoff(src.Value)));

cbElemLabel = addCheckbox('Element numbers', ...
    0.77,options.elemLabel, ...
    @(src,~) set(hElemLabel,'Visible', ...
    onoff(src.Value)));

cbEdge = addCheckbox('Element edges', ...
    0.70,1,@toggleEdges);

cbFace = addCheckbox('Face color', ...
    0.63,1,@toggleFaces);

cbAxis = addCheckbox('Show axes', ...
    0.56,0,@toggleAxes);

%% 11. Transparency slider

txtAlpha = addText( ...
    sprintf('Face opacity: %.2f',options.FaceAlpha), ...
    0.48);

slAlpha = uicontrol( ...
    'Parent',panel, ...
    'Style','slider', ...
    'Units','normalized', ...
    'Position',[0.08,0.43,0.84,0.045], ...
    'Min',0,'Max',1, ...
    'Value',options.FaceAlpha, ...
    'Callback',@changeAlpha);

%% 12. Line width slider

txtWidth = addText( ...
    sprintf('Line width: %.2f',options.LineWidth), ...
    0.36);

slWidth = uicontrol( ...
    'Parent',panel, ...
    'Style','slider', ...
    'Units','normalized', ...
    'Position',[0.08,0.31,0.84,0.045], ...
    'Min',0.1, ...
    'Max',max(3,options.LineWidth), ...
    'Value',options.LineWidth, ...
    'Callback',@changeWidth);

%% 13. Mesh information

addText(sprintf('Nodes: %d',nNode),0.23);
addText(sprintf('Elements: %d',nElem),0.17);

%% 14. Reset and export buttons

uicontrol( ...
    'Parent',panel, ...
    'Style','pushbutton', ...
    'String','Reset Display', ...
    'Units','normalized', ...
    'Position',[0.08,0.09,0.84,0.065], ...
    'FontSize',10, ...
    'Callback',@resetDisplay);

uicontrol( ...
    'Parent',panel, ...
    'Style','pushbutton', ...
    'String','Export Figure', ...
    'Units','normalized', ...
    'Position',[0.08,0.015,0.84,0.065], ...
    'FontSize',10, ...
    'Callback',@exportMesh);

%% =====================================================
% Nested functions
% ======================================================

    function str = onoff(value)

        if value
            str = 'on';
        else
            str = 'off';
        end

    end

    function obj = addCheckbox(label,y,value,callback)

        obj = uicontrol( ...
            'Parent',panel, ...
            'Style','checkbox', ...
            'String',label, ...
            'Units','normalized', ...
            'Position',[0.06,y,0.90,0.06], ...
            'Value',value, ...
            'FontSize',10, ...
            'BackgroundColor',[0.96,0.96,0.96], ...
            'Callback',callback);

    end

    function obj = addText(label,y)

        obj = uicontrol( ...
            'Parent',panel, ...
            'Style','text', ...
            'String',label, ...
            'Units','normalized', ...
            'Position',[0.08,y,0.84,0.05], ...
            'HorizontalAlignment','left', ...
            'BackgroundColor',[0.96,0.96,0.96], ...
            'FontSize',10);

    end

    function toggleEdges(src,~)

        if src.Value
            set(h,'EdgeColor',options.edgecolor);
        else
            set(h,'EdgeColor','none');
        end

    end

    function toggleFaces(src,~)

        if src.Value
            set(h,'FaceColor',options.facecolor);
        else
            set(h,'FaceColor','none');
        end

    end

    function toggleAxes(src,~)

        axis(ax,onoff(src.Value));

    end

    function changeAlpha(src,~)

        set(h,'FaceAlpha',src.Value);

        set(txtAlpha,'String', ...
            sprintf('Face opacity: %.2f',src.Value));

    end

    function changeWidth(src,~)

        set(h,'LineWidth',src.Value);

        set(txtWidth,'String', ...
            sprintf('Line width: %.2f',src.Value));

    end

    function resetDisplay(~,~)

        set(cbNode,'Value',options.showNode);
        set(cbNodeLabel,'Value',options.nodeLabel);
        set(cbElemLabel,'Value',options.elemLabel);
        set(cbEdge,'Value',1);
        set(cbFace,'Value',1);
        set(cbAxis,'Value',0);

        set(slAlpha,'Value',options.FaceAlpha);
        set(slWidth,'Value',options.LineWidth);

        set(hNode,'Visible', ...
            onoff(options.showNode));

        set(hNodeLabel,'Visible', ...
            onoff(options.nodeLabel));

        set(hElemLabel,'Visible', ...
            onoff(options.elemLabel));

        set(h, ...
            'FaceColor',options.facecolor, ...
            'EdgeColor',options.edgecolor, ...
            'FaceAlpha',options.FaceAlpha, ...
            'LineWidth',options.LineWidth);

        set(txtAlpha,'String', ...
            sprintf('Face opacity: %.2f', ...
            options.FaceAlpha));

        set(txtWidth,'String', ...
            sprintf('Line width: %.2f', ...
            options.LineWidth));

        axis(ax,'off');

    end

    function exportMesh(~,~)

        [file,path] = uiputfile( ...
            {'*.png','PNG Image (*.png)'; ...
             '*.pdf','PDF Vector Image (*.pdf)'; ...
             '*.eps','EPS Vector Image (*.eps)'; ...
             '*.jpg','JPEG Image (*.jpg)'; ...
             '*.tif','TIFF Image (*.tif)'}, ...
             'Export Mesh','VEM_mesh.png');

        if isequal(file,0)
            return;
        end

        filename = fullfile(path,file);

        [~,~,ext] = fileparts(filename);

        switch lower(ext)

            case {'.pdf','.eps'}

                exportgraphics(ax,filename, ...
                    'ContentType','vector', ...
                    'BackgroundColor','white');

            otherwise

                exportgraphics(ax,filename, ...
                    'Resolution',600, ...
                    'BackgroundColor','white');

        end

    end


end
