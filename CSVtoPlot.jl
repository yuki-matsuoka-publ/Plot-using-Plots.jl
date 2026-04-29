#++++++++++++++++++++++++++++++++++++++++++++++++
#
# CSVデータのプロットプログラム ver20230123
#
#+++++++++++++++++++++++++++++++++++++++++++++++

#パッケージのダウンロード
# using Pkg; Pkg.add("DataFrames"); Pkg.add("CSV"); Pkg.add("Plots"); Pkg.add("Statistics"); 
using DataFrames
using CSV
using Plots
using Statistics
using Printf: @sprintf

#***入力項目*******************************************************************
#*****************************************************************************

#---基本設定----------------------------------------
#バックエンドとフォントの設定
#フォントのダウンロード：（https://moji.or.jp/ipafont/ipaex00401/）
# ENV["GKS_ENCODING"] = "utf8"
# gr()
pyplot()

# 必要に応じて作業フォルダを変更してください
# cd(raw"<working-directory>")

#データファイル名(csvファイル)
#データファイルは「x軸の値，y軸の値, y2軸の値(ある場合)」とする
#複数のプロットを描画する場合は，上の順番で並べる
#CSVファイルにおいて，カラム名は設定する必要はない
#出力はsvg形式(プリントしても綺麗)
dataFile= "data.csv"
outputFIle = split(dataFile, ".")[1]


_header = false #CSVファイルにヘッダーがついているかどうか

#---グラフ設定---------------------------------
#ラベル名
xlabel = "Shear displacement δₛ [mm]"
ylabel = "Shear stress σₛ [MPa]"

#フォント
#日本語を用いる場合日本語フォント(例：MS Gothic)を指定できる．ただし英数字も日本語フォントで書かれてしまう
#times Arialなどが使用できる
guideFontName = "Times New Roman" #軸ラベル
tickFontName = "Times New Roman"#軸目盛
legendFontName = "Times New Roman" #凡例

# フォントサイズの設定
guideFontSize =10
tickFontSize = 10
legendFontSize = 8

#プロット図のサイズ
width =300
height = 300
_dpi = 600 #解像度


#凡例 の表示(trueで表示)
#複数プロットする場合，データセット数分の設定が必要()initial
displayLegend = true
legend=[

]
#凡例の位置
#使える記号 :right- :left- :top- :bottom- :inside- :best- :legend- :topright- :topleft- :bottomleft- :bottomright
legendPos =(0.0, 0.8)


# 凡例を2行2列で表示する設定
legendColumns=1 # (行数, 列数)

#線の設定
#プロットの書式　経路(:path)，折れ線プロット(:line) 散布図(:scatter)　など
#初期設定は折れ線プロット
#y2軸は設定無効
setPlotStyle = false
plotStyles = [
    :path
    :scatter
    :path
    :scatter
    :line
]

#線・散布図点の太さの設定 (デフォルト値は1.0)
lwSet = false
lw = [
    0.625
    0.5    
]

#線のスタイルの設定
#実線(:solid)，破線(:dash)，点線(dot)など
#デフォルトでは実線
#y2軸は未実装(自動的に破線に)
setLineStyle = true
lineStyles=[
    :dash
    :solid
    :dashdot
]

#データ点を同時に表示するか?，その大きさは
#散布図の場合は設定無効
setPlotScatter = false
plotScatter = [
               true
               true
               true
               false
               false
                ]

#データ点の形
setScatterShape = true
scatterShape = [
                :rect
                :circle
                :utriangle
                :diamond
                ]


# マーカーサイズの設定
SetMarkerSize = true
markerSizes =[
    3.0
    3.0
    3.0
    0.0
    2.5
]
markerSize = 2.3

# マーカーの塗りつぶし
# データ点を塗りつぶすか，輪郭のみにするか
SetMarkerFill = false
markerFills = [
    true
    true
    true
    false
    true
]
markerFill = true

# データ点を間引く
thinout = false
interval = 30
interval = 3

#色の設定
#デフォルトでは，データ一つなら黒，複数なら赤から青のグラデーションとなる
colorSet = true
colors = [
    Gray{Float64}(00/255)
    Gray{Float64}(150/255)
    Gray{Float64}(0/255)
    Gray{Float64}(0/255)
]

#余白の設定

bottomMargin = 0.5 #[mm]
leftMargin = 0.0
topMargin = 0.0

#---プロット設定------------------------------------
#複数のプロットを行うか?
overlap = true

#複数のy軸を設定するか? 機能停止中
yTwin = false

#軸範囲の設定
#(0,0)とすると，自動で軸範囲が設定される
#y2軸を設定したい場合はy軸も設定すること
xlimSet = (0,18)
ylimSet=(0.0,1.5)
y2limSet = (-0.00,0.0)

#アスペクト比の設定
aspectSet = true
aspRatio = 18/(1.5)/2

#軸目盛の数字表示設定
#:plain 整数，:scientific 1.0×10^4　のような表記になる， falseだと0.0の形
xtickFormatSet = true
xtickFormat = y -> @sprintf(" %.1f", y)
# xtickFormat = :scientific
ytickFormatSet = true
ytickFormat = y -> @sprintf(" %.1f", y)
# ytickFormat = :plain

#対数軸の設定
#[対数軸にするか(true/false)，対数のタイプ]
#log10, log2, ln or etc.
#lnだとエラーがでる
#[対数軸にするか，対数軸の底，最小の次数，最大の次数]
#現在次数は大小10まで
xLog = [false, :log10, 1,5]
yLog = [false, :log10, 1,2]

#軸反転
xFlipSet =false
yFlipSet = false

# 軸の位置を変える
xMirrorSet = false
yMirrorSet = false

#背景を透過する
transBack = false

#近似曲線のプロット(線形近似のみ)
#y2軸は設定無効
curveSet = false
#最小二乗法を用いた線形近似のみ実装
#軸が対数の場合，未実装
#近似曲線の色の設定：falseならプロットと同じ色
curveColorSet = false
curveColors = [:gray
              :gray
              :gray
              :gray
              ]
arrowSet = true
arrows =[
    :false
    :false
    :false
    :false
    :closed
]

#目盛りを非表示にする
nonTicks = false
nonAxis = false

# 補助線
nonGrid = false

# 図の枠線の設定 デフォルト (:axes), 四方 (:box), L字型(:semi), 枠なし(:none)
_framestyle = :axes

# 矢印の設定
#***入力項目以上********************************************************
#***********************************************************************


#---設定の処理---------------------------------
result = CSV.read(dataFile, DataFrame, header= _header)

#データセット数を取得
dataSize =size(result)
yTwin ? dataSet=Int(dataSize[2]/3) : dataSet=Int(dataSize[2]/2)
if !overlap
    dataSet =Int(1)
end
if displayLegend && length(legend) < dataSet
    println("Error! 凡例名を入力してください")
end
#プロット形式の初期化
if !setPlotStyle
    plotStyles = Array{Any}(undef,dataSet)
    plotStyles .= :path
end

#凡例の初期化
if !displayLegend
    legend = Array{Any}(undef,dataSet)
    legend .=""
end

#軸範囲の自動設定
if xlimSet == (0,0)
    xAuto = true
    xlimSet = (0,1)
else
    xAuto = false
end
if ylimSet == (0,0)
    yAuto = true
    ylimSet = (0,1)
else
    yAuto = false
end
if y2limSet == (0,0)
    y2Auto = true
    y2limSet = (0,1)
else
    y2Auto = false
end 

#対数グラフの補助線の設定(Log10のみ)
function hugou(num)
    if num <0
        return "⁻"
    else
        return ""
    end
end
    
function upper(num)
    num ==1 && return "¹"
    num ==2 && return "²"
    num ==3 && return "³"
    num ==4 && return "⁴"
    num ==5 && return "⁵"
    num ==6 && return "⁶"
    num ==7 && return "⁷"
    num ==8 && return "⁸"
    num ==9 && return "⁹"
    return ""
end

function tenTimes(num)
    if abs(num)<1000
        return "$(num)"
    else
        index =Int(log10(abs(num)))
        if num <0
            return "$(10^index)"
        else
            return "10e$(index)"
        end
    end
end 
xlab, xval = String[], Float64[]
for i in 1:9, j in -10:10
    if xLog[3] > j || xLog[4] <j
        continue
    end
    if j ==xLog[4] && i >1
        continue
    end
    push!(xval, i*10.0^j)
    if i ==1 
        if j ==0
            push!(xlab, "1")
        elseif j ==1
            push!(xlab, "10")
        else
            push!(xlab, "10$(hugou(j))$(upper(abs(j)))")
        end
    else
        push!(xlab, "")
    end
end
xval
xlab
ylab, yval = String[], Float64[]
for i in 1:10, j in -10:10
    if yLog[3] > j || yLog[4] <j
        continue
    end
    push!(yval, i*10.0^j)
    i==1 && push!(ylab, "10$(hugou(j))$(upper(abs(j)))")
end

#グラフの色の設定
if !colorSet
    if dataSet ==1
        colors=[RGB{Float16}(0,0,0)]
    else
        colors = palette(:darktest, dataSet)
    end
end

if length(colors) < dataSet
    println("Error! グラフの色を入力してください")
end

#線の太さの初期化
if !lwSet
    lw = Array{Any}(undef,dataSet)
    lw .= 1
end

#線のスタイルの初期化
if !setLineStyle
    lineStyles = Array{Any}(undef,dataSet)
    lineStyles .= :solid
end
#近似曲線の描写
function curveFit(index, data::DataFrame)
    if yTwin
        x= data[:,(index-1)*3+1]
        y= data[:.(index-1)*3+2]
    else
        x= data[:,(index-1)*2+1]
        y= data[:,(index-1)*2+2]
    end
    a=cov(x,y) / std(x)^2
    b=mean(y)-a*mean(x)
    return a, b
end

#データ点の形
if !setScatterShape
    scatterShape = Array{Any}(undef,dataSet)
    scatterShape .= :circle
end

# データ点の輪郭の設定
markerWidths = Array{Any}(undef,dataSet)
mcolors = Array{Any}(undef,dataSet) 
if SetMarkerFill
    for i in 1:dataSet
        # 配列のインデックスが範囲内かチェック
        fillValue = (i <= length(markerFills)) ? markerFills[i] : markerFill
        markerWidths[i] = fillValue ? 0 : 0.5
        mcolors[i]= fillValue ? colors[i] : RGB{Float16}(1.0,1.0,1.0)
    end
else
    markerWidths .= 0
    mcolors = colors
end

# マーカーサイズの設定
if !SetMarkerSize
    markerSizes .= 0
end

# global plot1= plot(result[:, 1], result[:, 2], xlabel="$(xlabel)", ylabel="$(ylabel)", xlim=(0,2.5), ylim=(-0.3, 2), size=(width, height), lc=colors[1], mc=mcolors[1], lw=2, ms=lw[1], msw=0, seriestype=plotStyles[1], linestyle=lineStyles[1] , label=legend[1], )

# 矢印の設定
if !arrowSet
    arrows = Array{Any}(undef,dataSet)
    arrows .= :false
end
#---プロット----------------------------------
if thinout && plotScatter[1] && plotStyles[1] ==:scatter
    global plot1= plot(result[1:interval:end, 1], result[1:interval:end, 2], xlabel="$(xlabel)", ylabel="$(ylabel)", xlim=xlimSet, ylim=ylimSet, size=(width, height), lc=colors[1], mc=mcolors[1], lw=lw[1], ms=lw[1], msw=0, seriestype=plotStyles[1], linestyle=lineStyles[1] , label=legend[1],arrow = arrows[1], framestyle = _framestyle,)
else
    global plot1= plot(result[:, 1], result[:, 2], xlabel="$(xlabel)", ylabel="$(ylabel)", xlim=xlimSet, ylim=ylimSet, size=(width, height), lc=colors[1], mc=mcolors[1], lw=lw[1], ms=lw[1], msw=0, seriestype=plotStyles[1], linestyle=lineStyles[1] , label=legend[1], arrow = arrows[1], framestyle = _framestyle, )
end
if setPlotScatter && plotScatter[1] && plotStyles[1]!=:scatter
    if thinout
        plot1 = plot!(result[1:interval:end, 1], result[1:interval:end,2], label = "", mc=mcolors[1], ms=markerSizes[1], msw=markerWidths[1], markershape=scatterShape[1], seriestype=:scatter,arrow = arrows[1],) 
    else
        plot1 = plot!(result[:, 1], result[:,2], label = "", mc=mcolors[1], ms=markerSizes[1], msw=markerWidths[1], markershape=scatterShape[1], seriestype=:scatter,arrow = arrows[1],) 
    end
end
#複数のプロット
if overlap && dataSet >1
    for i in 2 : dataSet
        if yTwin
            plot1 = plot!(result[:,(i-1)*3+1], result[:,(i-1)*3+2], lc=colors[i], mc=mcolors[i], lw=lw[i], ms=markerSizes[i], msw=markerWidths[i], markershape = scatterShape[i], seriestype=plotStyles[i], linestyle=lineStyles[i] , label=legend[i],arrow = arrows[i],)
            plot2 = twinx(plot1)
            plot1 = plot!(plot2, result[:,(i-1)*3+1], result[:,(i-1)*3+2], lc=colors[i], mc=mcolors[i], lw=lw[i], linestyle=:dash)
            if setPlotScatter && plotScatter[i] && plotStyles[i]!=:scatter
                plot3=twinx(plot1)
                plot1 = plot!(plot3, result[:,(i-1)*3+1], result[:,(i-1)*3+2], label = "", mc=mcolors[i], ms=markerSizes[i], msw=markerWidths[i], markershape=scatterShape[i], seriestype=:scatter,arrow = arrows[i],) 
            end
        else
            if thinout && plotScatter[i] && plotStyles[i] ==:scatter
                plot1 = plot!(result[1:interval:end,(i-1)*2+1], result[1:interval:end,(i-1)*2+2], lc=colors[i], mc=mcolors[i], lw=lw[i], ms=markerSizes[i], msw=markerWidths[i], markerShape = scatterShape[i], seriestype=plotStyles[i], linestyle=lineStyles[i] , label=legend[i],arrow = arrows[i],)
            else
                plot1 = plot!(result[:,(i-1)*2+1], result[:,(i-1)*2+2], lc=colors[i], mc=mcolors[i], lw=lw[i], ms=markerSizes[i], msw=markerWidths[i], markerShape = scatterShape[i], seriestype=plotStyles[i], linestyle=lineStyles[i] , label=legend[i],arrow = arrows[i],)   
            end
            if setPlotScatter && plotScatter[i] && plotStyles[i]!=:scatter
                if thinout
                    plot1 = plot!(result[1:interval:end,(i-1)*2+1], result[1:interval:end,(i-1)*2+2], label = "", mc=mcolors[i], ms=markerSizes[i], msw=markerWidths[i], markershape=scatterShape[i], seriestype=:scatter,arrow = arrows[i],) 
                else
                    plot1 = plot!(result[:,(i-1)*2+1], result[:,(i-1)*2+2], label = "", mc=mcolors[i], ms=markerSizes[i], msw=markerWidths[i], markershape=scatterShape[i], seriestype=:scatter,arrow = arrows[i],) 
                end
            end
        end
    end
end


#軸の自動設定
if xAuto && yAuto 
    plot1= plot!(xlim=:auto,ylim=:auto)
    yrange=ylims()
    ymarge = (yrange[2]-yrange[1])/30
    xrange=xlims()
    xmarge = (xrange[2]-xrange[1])/30
    plot1=plot!(xlim=(xrange[1], round(xrange[2]+xmarge; digits=5)), ylim=(yrange[1], round(yrange[2]+ymarge; digits=5)))
elseif xAuto
    plot1= plot!(xlim=:auto,)
    xrange=xlims()
    xmarge = (xrange[2]-xrange[1])/30
    plot1=plot!(xlim=(xrange[1], round(xrange[2]+xmarge; digits=5)))
elseif yAuto 
    plot1= plot!(ylim=:auto,)
    yrange=ylims()
    ymarge = (yrange[2]-yrange[1])/30
    plot1=plot!(ylim=(yrange[1], round(yrange[2]+ymarge; digits = 5)))
end

#対数軸の設定
#下のプログラムはpyplotでは使えない
if xLog[1]
    if xLog[2] ==:log10
        plot1=plot!(xscale=xLog[2], xticks=(xval, xlab))
    else
        plot1=plot!(xscale=yLog[2], )
    end
end
if yLog[1]
    if yLog[2] ==:log10
        plot1=plot!(yscale=xLog[2], yticks=(yval, ylab))
    else
        plot1=plot!(yscale=yLog[2], )
    end
end

#凡例の位置
plot1=plot!(legend=legendPos,  legend_columns = legendColumns)

#軸の反転
if xFlipSet
    xfip!()
end
if yFlipSet
    yflip!()
end



#近似曲線の描写
if !curveColorSet
    curveColors = colors
end
for i in 1: dataSet
    if curveSet
        a, b = curveFit(i, result)
        xrange= xlims()
        x= range(xrange[1], xrange[2], length=2)
        y= a*x.+b
        plot1 = plot!(x, y, lc=curveColors[i], lw=lw[i]+1, linestyle=:dot, label="")
        yAxis = "y"
        xAxis = "x"
        println("No.$(i) Plot's curve fit : $(yAxis)= $(a)* $(xAxis)+ $(b)" )
    end
end
#軸・目盛りの非表示
if nonTicks
    plot1 = plot!(xticks = nothing, yticks = nothing)
end
if nonAxis
    plot1 = plot!(axis = false)
end

#透過設定
if transBack
    plot1 =plot!(background_color = RGBA(0,0,0,0))
end 



#目盛りの小数・整数設定

if xtickFormatSet 
    plot1 = plot!(xformatter = xtickFormat)
else
    plot1 = plot!(xformatter = x-> string(round(x, digits=3)))
end
if ytickFormatSet 
    plot1 = plot!(yformatter = ytickFormat)
else
    plot1 = plot!(yformatter = y ->string(round(y, digits=3)))
end

#軸や目盛りの書式設定
plot1=plot!(guidefont = font(guideFontName, guideFontSize, RGB(0,0,0)), tickfont=font(tickFontName, tickFontSize, RGB(0,0,0)), legendfont = font(legendFontName, legendFontSize, RGB(0,0,0)), fontalpha=1.0)



# 補助線の設定
if nonGrid
    plot1 = plot!(gridlinewidth=0)
end

# y軸の移動
if yMirrorSet
    plot1 = plot!(ymirror = true)
end


# 余白の設定
plot1 = plot!(; bottom_margin=bottomMargin*Plots.PlotMeasures.mm)
plot1 = plot!(; left_margin=leftMargin*Plots.PlotMeasures.mm)
plot1 = plot!(; top_margin=topMargin*Plots.PlotMeasures.mm)

#アスペクト比の設定
if aspectSet
    plot1 = plot!(aspect_ratio= aspRatio)
end


# plot1 = plot!(xticks = ([1.0, 1.5, 2.0, 2.5, 3.0], ["M", "1.5M", "2M", "2.5M", "3M"]))
#---図の保存・出力-----------------------------
if !isdir("picture")
    mkdir("picture")
end
plot1 = plot!(plot1, dpi=_dpi, )
# savefig(plot1, "$(outputFIle).png",)
# savefig(plot1, "$(outputFIle).tif",)
savefig(plot1, "$(outputFIle).svg")

# 60Plots.mm
println("figure dpi: $(_dpi)")
display(plot1)
# xlims()
