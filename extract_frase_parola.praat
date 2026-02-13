# Praat script - BATCH EXTRACT from "frase" and "parola" tiers
# Names output files using labels from "trascrizione" tier
# Outputs to separate directories: context_NO and feature_NO

# =============================================================================
# CONFIGURATION
# =============================================================================

# Base output directory (will create subfolders context_NO and feature_NO)
base_output_dir$ = "/Users/ginasaviano/Documents/Gent/PhD Materials/Phonetics/Praat files/Neapolitan prosody project/Giulia"

# Tier names
frase_tier_name$ = "frase"
parola_tier_name$ = "parola"
trascrizione_tier_name$ = "trascrizione"

# Labels to look for
frase_label$ = "cont"
parola_label$ = "1"

# Output subdirectories
context_folder$ = "context_SI"
feature_folder$ = "feature_SI"

# =============================================================================
# MAIN SCRIPT
# =============================================================================

# Create output directories
context_output_dir$ = base_output_dir$ + "/" + context_folder$
feature_output_dir$ = base_output_dir$ + "/" + feature_folder$

createDirectory: base_output_dir$
createDirectory: context_output_dir$
createDirectory: feature_output_dir$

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
appendInfoLine: "Context output (frase/cont): ", context_output_dir$
appendInfoLine: "Feature output (parola/1): ", feature_output_dir$
appendInfoLine: "============================================================"
appendInfoLine: ""

total_context_extracted = 0
total_feature_extracted = 0
processed_files = 0

# Process each audio file
for i from 1 to n_sounds
    sound_id = sound_ids#[i]
    sound_name$ = sound_names$[i]
    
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
    
    # Get tier numbers
    selectObject: textgrid_id
    n_tiers = Get number of tiers
    
    frase_tier = 0
    parola_tier = 0
    trascrizione_tier = 0
    
    for t from 1 to n_tiers
        tier_name_t$ = Get tier name: t
        if tier_name_t$ = frase_tier_name$
            frase_tier = t
        elsif tier_name_t$ = parola_tier_name$
            parola_tier = t
        elsif tier_name_t$ = trascrizione_tier_name$
            trascrizione_tier = t
        endif
    endfor
    
    # Check if all tiers were found
    if frase_tier = 0
        appendInfoLine: "  WARNING: Tier '", frase_tier_name$, "' not found - skipping"
        appendInfoLine: ""
        goto NEXT_FILE
    endif
    
    if parola_tier = 0
        appendInfoLine: "  WARNING: Tier '", parola_tier_name$, "' not found - skipping"
        appendInfoLine: ""
        goto NEXT_FILE
    endif
    
    if trascrizione_tier = 0
        appendInfoLine: "  WARNING: Tier '", trascrizione_tier_name$, "' not found - skipping"
        appendInfoLine: ""
        goto NEXT_FILE
    endif
    
    file_had_extractions = 0
    
    # =========================================================================
    # EXTRACT FROM "frase" TIER (label "cont") -> context_SI
    # =========================================================================
    
    selectObject: textgrid_id
    n_frase_intervals = Get number of intervals: frase_tier
    context_count = 0
    
    for interval from 1 to n_frase_intervals
        selectObject: textgrid_id
        label$ = Get label of interval: frase_tier, interval
        
        if label$ = frase_label$
            start_time = Get start time of interval: frase_tier, interval
            end_time = Get end time of interval: frase_tier, interval
            
            # Find the trascrizione label at the midpoint of this interval
            midpoint = (start_time + end_time) / 2
            trascrizione_interval = Get interval at time: trascrizione_tier, midpoint
            trascrizione_label$ = Get label of interval: trascrizione_tier, trascrizione_interval
            
            # Clean the label (remove spaces, special characters if needed)
            trascrizione_label$ = replace$(trascrizione_label$, " ", "_", 0)
            
            if trascrizione_label$ = ""
                trascrizione_label$ = "unnamed_" + string$(context_count + 1)
            endif
            
            # Extract the segment
            selectObject: sound_id
            Extract part: start_time, end_time, "rectangular", 1, "no"
            segment_id = selected("Sound")
            
            # Create filename
            output_filename$ = trascrizione_label$ + "_context_SI.wav"
            output_path$ = context_output_dir$ + "/" + output_filename$
            
            # Check if file already exists, add number if needed
            if fileReadable(output_path$)
                context_count = context_count + 1
                output_filename$ = trascrizione_label$ + "_context_SI_" + string$(context_count) + ".wav"
                output_path$ = context_output_dir$ + "/" + output_filename$
            endif
            
            # Save the segment
            Save as WAV file: output_path$
            
            start_time_str$ = fixed$(start_time, 3)
            end_time_str$ = fixed$(end_time, 3)
            appendInfoLine: "  [CONTEXT] '", trascrizione_label$, "' [", start_time_str$, "s - ", end_time_str$, "s] -> ", output_filename$
            
            # Clean up
            removeObject: segment_id
            
            total_context_extracted = total_context_extracted + 1
            file_had_extractions = 1
        endif
    endfor
    
    # =========================================================================
    # EXTRACT FROM "parola" TIER (label "1") -> feature_SI
    # =========================================================================
    
    selectObject: textgrid_id
    n_parola_intervals = Get number of intervals: parola_tier
    feature_count = 0
    
    for interval from 1 to n_parola_intervals
        selectObject: textgrid_id
        label$ = Get label of interval: parola_tier, interval
        
        if label$ = parola_label$
            start_time = Get start time of interval: parola_tier, interval
            end_time = Get end time of interval: parola_tier, interval
            
            # Find the trascrizione label at the midpoint of this interval
            midpoint = (start_time + end_time) / 2
            trascrizione_interval = Get interval at time: trascrizione_tier, midpoint
            trascrizione_label$ = Get label of interval: trascrizione_tier, trascrizione_interval
            
            # Clean the label (remove spaces, special characters if needed)
            trascrizione_label$ = replace$(trascrizione_label$, " ", "_", 0)
            
            if trascrizione_label$ = ""
                trascrizione_label$ = "unnamed_" + string$(feature_count + 1)
            endif
            
            # Extract the segment
            selectObject: sound_id
            Extract part: start_time, end_time, "rectangular", 1, "no"
            segment_id = selected("Sound")
            
            # Create filename
            output_filename$ = trascrizione_label$ + "_feature_SI.wav"
            output_path$ = feature_output_dir$ + "/" + output_filename$
            
            # Check if file already exists, add number if needed
            if fileReadable(output_path$)
                feature_count = feature_count + 1
                output_filename$ = trascrizione_label$ + "_feature_SI_" + string$(feature_count) + ".wav"
                output_path$ = feature_output_dir$ + "/" + output_filename$
            endif
            
            # Save the segment
            Save as WAV file: output_path$
            
            start_time_str$ = fixed$(start_time, 3)
            end_time_str$ = fixed$(end_time, 3)
            appendInfoLine: "  [FEATURE] '", trascrizione_label$, "' [", start_time_str$, "s - ", end_time_str$, "s] -> ", output_filename$
            
            # Clean up
            removeObject: segment_id
            
            total_feature_extracted = total_feature_extracted + 1
            file_had_extractions = 1
        endif
    endfor
    
    if file_had_extractions = 1
        processed_files = processed_files + 1
    else
        appendInfoLine: "  No matching segments found"
    endif
    
    appendInfoLine: ""
    
    label NEXT_FILE
endfor

# Final summary
appendInfoLine: "============================================================"
appendInfoLine: "BATCH PROCESSING COMPLETE!"
appendInfoLine: "============================================================"
appendInfoLine: "Files processed successfully: ", processed_files, "/", n_files
appendInfoLine: "Total context segments (frase/cont): ", total_context_extracted
appendInfoLine: "Total feature segments (parola/1): ", total_feature_extracted
appendInfoLine: "============================================================"
appendInfoLine: "Context files saved to: ", context_output_dir$
appendInfoLine: "Feature files saved to: ", feature_output_dir$
appendInfoLine: "============================================================"
