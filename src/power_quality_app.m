function app = power_quality_app()
% Programmatic MATLAB app using App Designer UI components.
[t,v,fs,f0]=demo_waveform();
fig=uifigure('Name','Power Quality Analyzer','Position',[100 100 1050 700]);
grid=uigridlayout(fig,[3 2]); grid.RowHeight={36,'1x','1x'}; grid.ColumnWidth={'2x','1x'};
btn=uibutton(grid,'push','Text','Load voltage CSV','ButtonPushedFcn',@loadFile);
btn.Layout.Row=1; btn.Layout.Column=1;
status=uilabel(grid,'Text',''); status.Layout.Row=1; status.Layout.Column=2;
wave=uiaxes(grid); wave.Layout.Row=2; wave.Layout.Column=1;
rmsax=uiaxes(grid); rmsax.Layout.Row=3; rmsax.Layout.Column=1;
tbl=uitable(grid); tbl.Layout.Row=[2 3]; tbl.Layout.Column=2;
render();
app=fig;
    function loadFile(~,~)
        [name,path]=uigetfile('*.csv','Select a time,voltage CSV');
        if isequal(name,0), return; end
        try
            data=readmatrix(fullfile(path,name));
            if size(data,2)<2 || size(data,1)<2 || any(~isfinite(data(:,1:2)),'all')
                error('PQ:CSV','CSV must contain finite time and voltage columns.');
            end
            dt=diff(data(:,1));
            if any(dt<=0) || max(abs(dt-median(dt)))>0.01*median(dt)
                error('PQ:CSV','Time samples must be uniformly spaced.');
            end
            newFs=1/median(dt);
            analyze_power_quality(data(:,2),newFs,f0,230);
            t=data(:,1); v=data(:,2); fs=newFs;
            render();
        catch err
            uialert(fig,err.message,'Import failed');
        end
    end
    function render()
        r=analyze_power_quality(v,fs,f0,230);
        plot(wave,t,v); title(wave,'Voltage waveform'); xlabel(wave,'Time (s)'); ylabel(wave,'V');
        plot(rmsax,t(1)+r.time,r.rms,'b',t(1)+r.time,r.reference,'k--');
        title(rmsax,'Causal RMS and adaptive reference'); xlabel(rmsax,'Time (s)'); ylabel(rmsax,'V');
        status.Text=sprintf('THD %.2f%% | %d events',r.thd_percent,numel(r.events));
        tbl.Data=struct2table(r.events);
    end
end
