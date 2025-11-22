import argparse, json5
from jinja2 import Environment, FileSystemLoader
import os
import subprocess
from pathlib import Path

def parse_board(data, verbose=False):
    print("Parsing input..")
    ret = []
    y = 0
    for row in data:
        x = 0
        w = 1
        h = 1
        for e in row:
            if isinstance(e, str):
                ret.append((x,-y,w,h))
                if verbose:
                    print(f"key at {x},{y}, w={w}, h={h}")
                x += w
                w = 1
                h = 1
            else:
                if "x" in e:
                    x += e["x"]
                if "y" in e:
                    y += e["y"]
                if "w" in e:
                    w = e["w"]
                if "h" in e:
                    h = e["h"]
        y += 1
    return ret

def calc_screw_locations(board):
    # find screw locations
    corners = set()
    for k in board:
        x0 = k[0]
        x1 = x0 + k[2]
        y0 = k[1]-(k[3]-1)
        y1 = y0 + k[3]
        corners.add((x0,y0))
        corners.add((x1,y0))
        corners.add((x0,y1))
        corners.add((x1,y1))

    corners = list(corners)

    max_x = max(map(lambda c: c[0], corners))
    min_x = min(map(lambda c: c[0], corners))
    max_y = max(map(lambda c: c[1], corners))
    min_y = min(map(lambda c: c[1], corners))

    corners = list(filter(lambda c: c[0] not in [max_x, min_x], corners))

    corners = list(filter(lambda c: c[1] not in [max_y, min_y], corners))

    bottomleft  = max(corners, key=lambda k: -k[0]-k[1])
    bottomright = max(corners, key=lambda k: k[0]-k[1])
    topleft     = max(corners, key=lambda k: -k[0]+k[1])
    topright    = max(corners, key=lambda k: k[0]+k[1])

    screws=[bottomleft, bottomright, topleft, topright]

    return screws

def preprocess(board, verbose=False):
    print("Preprocessing parsed data..")
    plate = {}

    plate['x0'] = min([k[0] for k in board])
    plate['y0'] = min([k[1] for k in board])
    if verbose:
        print(f"min x is {plate['x0']}")
        print(f"min y is {plate['y0']}")

    plate['x1'] = max([k[0]+k[2] for k in board])
    plate['y1'] = max([k[1]+k[3] for k in board])
    if verbose:
        print(f"max x is {plate['x1']}")
        print(f"max y is {plate['y1']}")

    plate['w'] = plate['x1'] - plate['x0']
    plate['h'] = plate['y1'] - plate['y0']

    board = [(k[0]-plate['x0'],k[1]-plate['y0'],k[2],k[3]) for k in board]

    screws = calc_screw_locations(board)

    return (board, plate, screws)

def render_board(board, plate, screws, template, output_file):
    print(f"Rendering board to {output_file}..")
    env = Environment(loader=FileSystemLoader("."))
    template = env.get_template(f"templates/{template}")
    with open(output_file, "w") as f:
        f.write(template.render(plate=plate, keys=board, screws=screws))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "input_file",
        help="Path to input JSON file to use"
    )
    parser.add_argument(
        "--template",
        default="template.scad",
        help="Which template to use for generating the output. Must be relative to the templates/ directory"
    )
    parser.add_argument(
        "--export",
        "-e",
        choices=["stl", "off", "amf", "3mf"],
        help="use OpenSCAD to export a 3D model of this type",
    )
    parser.add_argument(
        "--verbose",
        "-v",
        action="store_true",
        help="Print more output"
    )
    args = parser.parse_args()

    stem = Path(args.input_file).stem
    template_stem = Path(args.template).stem
    output_file = os.path.join('output/', f"{stem}-{template_stem}.scad")
    export_file = os.path.join('export/', f"{stem}-{template_stem}.{args.export}")

    with open(args.input_file) as f:
        text = f.read()
        data = json5.loads(f"[{text}]")

    subprocess.run(["mkdir", "-p", "output"])

    board = parse_board(data, args.verbose)
    (board,plate,screws) = preprocess(board, args.verbose)
    render_board(board, plate, screws, args.template, output_file)

    if args.export:
        print(f"Exporting to {export_file} using openscad..")
        subprocess.run(["mkdir", "-p", "export"])
        subprocess.run(["openscad", output_file, "-o", export_file])

    print("Done!")

main()