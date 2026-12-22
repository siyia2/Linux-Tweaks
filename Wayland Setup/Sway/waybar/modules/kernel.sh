#!/bin/bash
version=$(uname -r)
printf '%s\nLinux kernel: %s\n' "${version%%-*}" "$version"
