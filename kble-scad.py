import argparse, json5
from jinja2 import Environment, FileSystemLoader


def parse_board(data):
    ret = []
    y = 0
    for row in data:
        x = 0
        w = 1
        h = 1
        for e in row:
            if isinstance(e, str):
                ret.append((x,-y,w,h))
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

def preprocess(board):
    plate = {}

    plate['x0'] = min([k[0] for k in board])
    plate['y0'] = min([k[1] for k in board])
    print(f"min x is {plate['x0']}")
    print(f"min y is {plate['y0']}")

    plate['x1'] = max([k[0]+k[2] for k in board])
    plate['y1'] = max([k[1]+k[3] for k in board])
    print(f"max x is {plate['x1']}")
    print(f"max y is {plate['y1']}")

    plate['w'] = plate['x1'] - plate['x0']
    plate['h'] = plate['y1'] - plate['y0']

    board = [(k[0]-plate['x0'],k[1]-plate['y0'],k[2],k[3]) for k in board]

    return (board, plate)

def render_board(board, plate, output_file):
    env = Environment(loader=FileSystemLoader("."))
    template = env.get_template("templates/template.scad")
    with open(output_file, "w") as f:
        f.write(template.render(plate=plate, keys=board))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("input_file")
    parser.add_argument("output_file")
    args = parser.parse_args()

    with open(args.input_file) as f:
        text = f.read()
        data = json5.loads(f"[{text}]")

    board = parse_board(data)
    (board,plate) = preprocess(board)
    render_board(board, plate, args.output_file)

main()