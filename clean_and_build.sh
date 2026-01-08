#!/bin/bash

rm -rf build
rm -rf dist
rm -rf pytorch3d.egg-info

# Also remove any cached compiled modules
find . -type f -name "*.so" -delete
find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true

# export TORCH_CUDA_ARCH_LIST="12.0"
export FORCE_CUDA=1

# Uninstall completely, including dependencies cache
python -m pip uninstall pytorch3d -y
pip cache purge

# Install in development mode with limited parallel jobs
MAX_JOBS=8 pip install -e . --no-build-isolation

# Verify the installation loaded the correct .so file
python -c "import pytorch3d._C; print('Successfully imported pytorch3d._C')"

# Run tests
CUDA_LAUNCH_BLOCKING=1 python -m pytest tests/test_ball_query.py::TestBallQuery::test_ball_query_vs_python_square_cuda -v
