# Praat script - BATCH EXTRACT label "2" from "parola" tier
# This script automatically processes ALL audio+TextGrid files in a directory

# =============================================================================
# CONFIGURATION
# =============================================================================

# Directory containing your audio and TextGrid files
input_directory$ = "/Users/ginasaviano/Documents/Gent/PhD Materials/Phonetics/Praat files/Neapolitan prosody project/feature_SI"

# Tier to extract from
tier_name$ = "parola"

# Label to extract
target_label$ = "2"

# Output directory
output_dir$ = "/Users/ginasaviano/Downloads/Output/feature_SI"

# =============================================================================
# MAIN SCRIPT
# =============================================================================

# Create output directory
createDirectory: output_dir$

# Get all selected objects
n_sounds = numberOfSelected("Sound")
n_textgrids = numberOfSelected("TextGrid")

if n_sounds = 0
    exitScript: "No Sound objects selected. Please select your audio files."
endif

if n_textgrids = 0
    exitScript: "No TextGrid objects selected. Please select your TextGrid files."
endif

# Store selected object IDs in arrays
sound_ids# = selected#("Sound")
textgrid_ids# = selected#("TextGrid")

# Store names in string arrays
for i from 1 to n_sounds
    selectObject: sound_ids#[i]
    sound_names$[i] = selected$("Sound")
endfor

for i from 1 to n_textgrids
    selectObject: textgrid_ids#[i]
    textgrid_names$[i] = selected$("TextGrid")
endfor

n_files = n_sounds

writeInfoLine: "============================================================"
appendInfoLine: "BATCH EXTRACTION - Processing ", n_sounds, " Sound(s) and ", n_textgrids, " TextGrid(s)"
appendInfoLine: "============================================================"
appendInfoLine: "Output directory: ", output_dir$
appendInfoLine: "Target tier: ", tier_name$
appendInfoLine: "Target label: ", target_label$
appendInfoLine: "============================================================"
appendInfoLine: ""

total_extracted = 0
processed_files = 0

# Process each audio file
for i from 1 to n_sounds
    sound_id = sound_ids#[i]
    sound_name$ = sound_names$[i]
    base_name$ = sound_name$
    
    # Find matching TextGrid
    textgrid_id = 0
    for j from 1 to n_textgrids
        tg_name$ = textgrid_names$[j]
        if index(tg_name$, sound_name$) > 0
            textgrid_id = textgrid_ids#[j]
            goto FOUND_PAIR
        endif
    endfor
    
    # Try pairing by position if no name match
    if i <= n_textgrids
        textgrid_id = textgrid_ids#[i]
    endif
    
    label FOUND_PAIR
    
    if textgrid_id = 0
        appendInfoLine: "  Skipping ", sound_name$, ": No matching TextGrid"
        appendInfoLine: ""
        goto NEXT_FILE
    endif
    
    appendInfoLine: "Processing: ", sound_name$
    appendInfoLine: "---"
    
    # Process this file
    selectObject: textgrid_id
    n_tiers = Get number of tiers
    
    # Find the target tier
    tier_number = 0
    for t from 1 to n_tiers
        tier_name_t$ = Get tier name: t
        if tier_name_t$ = tier_name$
            tier_number = t
        endif
    endfor
    
    # Check if tier was found
    if tier_number = 0
        appendInfoLine: "  WARNING: Tier '", tier_name$, "' not found - skipping"
        appendInfoLine: ""
        goto NEXT_FILE
    endif
    
    # Check if it's an interval tier
    tier_is_interval = Is interval tier: tier_number
    if tier_is_interval = 0
        appendInfoLine: "  WARNING: Tier '", tier_name$, "' is not an interval tier - skipping"
        appendInfoLine: ""
        goto NEXT_FILE
    endif
    
    # Extract segments
    n_intervals = Get number of intervals: tier_number
    extracted_count = 0
    
    for interval from 1 to n_intervals
        selectObject: textgrid_id
        label$ = Get label of interval: tier_number, interval
        
        # Check if this is the target label
        if label$ = target_label$
            start_time = Get start time of interval: tier_number, interval
            end_time = Get end time of interval: tier_number, interval
            
            # Extract the segment
            selectObject: sound_id
            Extract part: start_time, end_time, "rectangular", 1, "no"
            segment_id = selected("Sound")
            
            # Create filename
            if extracted_count = 0
                output_filename$ = base_name$ + "_no.wav"
            else
                counter_str$ = string$(extracted_count + 1)
                output_filename$ = base_name$ + "_no_" + counter_str$ + ".wav"
            endif
            
            output_path$ = output_dir$ + "/" + output_filename$
            
            # Save the segment
            Save as WAV file: output_path$
            
            start_time_str$ = fixed$(start_time, 3)
            end_time_str$ = fixed$(end_time, 3)
            appendInfoLine: "  Extracted [", start_time_str$, "s - ", end_time_str$, "s] -> ", output_filename$
            
            # Clean up
            removeObject: segment_id
            
            extracted_count = extracted_count + 1
        endif
    endfor
    
    if extracted_count = 0
        appendInfoLine: "  No segments with label '", target_label$, "' found"
    else
        total_extracted = total_extracted + extracted_count
        processed_files = processed_files + 1
    endif
    
    appendInfoLine: ""
    
    label NEXT_FILE
endfor

# Final summary
appendInfoLine: "============================================================"
appendInfoLine: "BATCH PROCESSING COMPLETE!"
appendInfoLine: "============================================================"
appendInfoLine: "Files processed successfully: ", processed_files, "/", n_files
appendInfoLine: "Total segments extracted: ", total_extracted
appendInfoLine: "Output saved to: ", output_dir$
appendInfoLine: "============================================================"
