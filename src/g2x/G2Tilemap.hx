package g2x;

import g2x.G2;
import g2x.G2Camera;

class G2Tilemap extends G2Object {
    public var widthInTiles:Int;
    public var heightInTiles:Int;
    public var tileSize:Int;
    public var data:Array<Array<Int>>;
    private var brush:G2Sprite;
    public var skipEmptyIndex:Bool = true;
    public var camera:G2Camera;
    public function new(WidthInTiles:Int, HeightInTiles:Int, TileSize:Int) {
        super();
        widthInTiles = WidthInTiles;
        heightInTiles = HeightInTiles;
        tileSize = TileSize;
        this.width = widthInTiles * tileSize;
        this.height = heightInTiles * tileSize;
        
        data = [];
        for (y in 0...heightInTiles) {
            var row = [];
            for (x in 0...widthInTiles) {
                row.push(0);
            }
            data.push(row);
        }
        brush = new G2Sprite();
    }

    public function loadGraphic(tileGraphicPath:String):Bool {
        if (!brush.loadGraphic(tileGraphicPath, tileSize, tileSize)) {
            trace("[G2Tilemap] FAILED TO LOAD T3X!");
            return false;
        }
        return true;
    }

    public function setTile(X:Int, Y:Int, TileIndex:Int):Void {
        if (X >= 0 && X < widthInTiles && Y >= 0 && Y < heightInTiles) {
            data[Y][X] = TileIndex;
        }
    }

    public function getTile(X:Int, Y:Int):Int {
        if (X >= 0 && X < widthInTiles && Y >= 0 && Y < heightInTiles) {
            return data[Y][X];
        }
        return 0;
    }

    public function checkTileCollision(x:Float, y:Float, width:Float, height:Float):Bool {
        var w = width > 0 ? width : tileSize;
        var h = height > 0 ? height : tileSize;
        var localX = x - this.x;
        var localY = y - this.y;
        var left = Std.int(localX / tileSize);
        var right = Std.int((localX + w - 0.1) / tileSize);
        var top = Std.int(localY / tileSize);
        var bottom = Std.int((localY + h - 0.1) / tileSize);
        if (left > right) { var temp = left; left = right; right = temp; }
        if (top > bottom) { var temp = top; top = bottom; bottom = temp; }
        for (ty in top...bottom + 1) {
            for (tx in left...right + 1) {
                if (ty >= 0 && ty < heightInTiles && tx >= 0 && tx < widthInTiles) {
                    if (data[ty][tx] == 2) {
                        return true;
                    }
                }
            }
        }
        return false;
    }

    public function loadMapFromCSV(MapData:String, TileSize:Int):Void {
        tileSize = TileSize;
        var rows = MapData.split("\n");
        heightInTiles = rows.length;
        if (heightInTiles > 0) {
            widthInTiles = rows[0].split(",").length;
            data = [];
            this.width = widthInTiles * tileSize;
            this.height = heightInTiles * tileSize;
            for (y in 0...heightInTiles) {
                var cols = rows[y].split(",");
                var row = [];
                for (x in 0...widthInTiles) {
                    var val = Std.parseInt(cols[x]);
                    row.push(val != null ? val : 0);
                }
                data.push(row);
            }
        }
    }

    override public function update():Bool {
        if (!visible || alpha <= 0 || brush == null) return false;
        if (widthInTiles <= 0 || heightInTiles <= 0 || data.length == 0) return false;
        var framesPerRow:Int = Std.int(brush.sheetWidth / tileSize);
        var maxTiles:Int = framesPerRow * Std.int(brush.sheetHeight / tileSize);
        brush.alpha = this.alpha;
        brush.scale.x = this.scale.x;
        brush.scale.y = this.scale.y;
        brush.color = this.color;
        // Use active camera globals (set by G2Camera during its draw pass) so
        // culling matches the actual view, including zoom.
        var camX = G2.cameraX;
        var camY = G2.cameraY;
        var zoom = G2.cameraZoom > 0 ? G2.cameraZoom : 1;
        var screenWidth = (this.bottom ? G2.BOTTOM_WIDTH : G2.WIDTH) / zoom;
        var screenHeight = G2.HEIGHT / zoom;
        var startTileX = Std.int(Math.max(0, Math.floor(camX / tileSize))) - 1;
        var endTileX = Std.int(Math.min(widthInTiles, Math.ceil((camX + screenWidth) / tileSize))) + 1;
        var startTileY = Std.int(Math.max(0, Math.floor(camY / tileSize))) - 1;
        var endTileY = Std.int(Math.min(heightInTiles, Math.ceil((camY + screenHeight) / tileSize))) + 1;
        for (y in startTileY...endTileY) {
            if (y < 0 || y >= data.length) continue;
            var row = data[y];
            if (row == null) continue;
            for (x in startTileX...endTileX) {
                if (x < 0 || x >= row.length) continue;
                var tileIndex = row[x];
                if (skipEmptyIndex && tileIndex == 0) continue;
                if (tileIndex < 0 || tileIndex >= maxTiles) continue;
                var srcX:Float = (tileIndex % framesPerRow) * tileSize;
                var srcY:Float = Math.floor(tileIndex / framesPerRow) * tileSize;
                brush.setSourceRect(srcX, srcY, tileSize, tileSize);
                brush.drawRaw(this.x + (x * tileSize), this.y + (y * tileSize));
            }
        }
        return true;
    }
}
