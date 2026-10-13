#!/bin/bash
# DEV ONLY: copy the working-tree files under edit into the scratch copy (never runs on the repo).
R="/Users/guoyong/AI开发项目/Idea Lab/reactor-idle/product/energy-factory-p5"
cp "$R/src/p5_main.gd" "$R/src/p5_view.gd" /tmp/r2b/scratch/src/
cp "$R/tests/p5_d1_runner.gd" /tmp/r2b/scratch/tests/
