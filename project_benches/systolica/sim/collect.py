# Copyright © 2025 <Your Name>
# All Rights Reserved.
#
# This file was created by the author as part of a take-home interview
# assignment and is provided for evaluation purposes only.

import os
import re
import subprocess as sb
#log_files=sb.run(["ls","*.log"], capture_output=True, text=True)
summary="regression_collect.txt"
log_files=sb.run("ls *.log", capture_output=True, text=True, shell=True)
erros=0
print(log_files.stdout)
if not os.path.exists(summary):
    log_f=open(summary,'x')

fw= open(summary,'w')
for lf in log_files.stdout.strip().splitlines():
    print(lf)
    with open(lf,'r') as f:
        for i, line in enumerate(f):
            t_err=re.search(r"#\s*UVM_ERROR\s*:\s*([0-9]+)",line)
            if t_err:
                print(int(t_err.group(1)))
                erros+=int(t_err.group(1))
                p_err=int(t_err.group(1))
            t_name=re.search(r"\+UVM_TESTNAME=([a-zA-Z0-9_]+)\"",line)
            if t_name :
                print((t_name.group(1)))
                p_name=t_name.group(1)
            
        if t_name is None:
            fw.write(f"TestName:None, Error: {p_err}\n")
        else :
            fw.write(f"TestName:{p_name} Error: {p_err}\n")
print (erros)

fw.write(f"Total Error: {erros}\n")
fw.close()


random_string="afKAJGYFLAFBlkbjvbliuh"
array=[45,3,63,87,23,15,63,86,23,72,45,2,4,54,62,]
#array.sort(reverse=True)
print (array[1])
for i in range(len(array)-1):
    for j in range(i+1,len(array)):
        if array[j]>  array[i]:
            array[j], array[i] = array[i], array[j]
print(array[1])

input_file="687.log"
output_file="out.log"
#if os.path.exists(output_file):
#    f=open(output_file,'x')
fo=open(output_file,'w')
with open(input_file,'r') as f:
    for line in f:
        match=re.search(r"^([a-zA_Z0-9]+)$",line)
        if match:
           fo.write(match.group(1))
fo.close() 

freq={}
newlist=[]
for ch in random_string:
    freq[ch] = freq.get(ch,0)+1
for i in freq:
    if freq[i]==1:
        newlist.append(i)
print(newlist)

import random
tests=["systolica_test"]
random.seed(5)
TEST_NUM=2
log_file=[]
for j in tests:
    for i in range(TEST_NUM):
        test_seed=random.randint(1230,10000)
        cmd=f"make run_cli TESTNAME={j} TEST_SEED={test_seed}"
        print(cmd)
        log_file.append(j+"_"+str(test_seed)+".log")
        os.system(cmd)
uvm_error=re.compile(r"#\s*UVM_ERROR\s*:\s*(\d+)")
total_error=0

fw=open(summary,'a')
fw.write(f"{'TEST_NAME':20s}{'ERROR':>6s}{'SEED':>8s}\n")
for i in log_file:
    print("search "+i)
    name=re.search(r"([a-zA-Z_]+)_(\d+)\.log",i)
    with open(i,'r') as f:
        for line in f:
            err_num=uvm_error.search(line)
            if err_num:
                fw.write(f"{name.group(1):20s}{int(err_num.group(1)):>6d}{name.group(2):>8s}\n")
