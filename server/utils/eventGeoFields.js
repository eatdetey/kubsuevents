function extractEventGeoFields(body = {}, currentRegistrationRequired = false) {
  const fields = {};

  if (body.latitude !== undefined && body.latitude !== null) {
    if (body.latitude === '') {
      fields.latitude = null;
    } else {
      const lat = Number(body.latitude);
      if (!Number.isFinite(lat) || lat < -90 || lat > 90) {
        return { error: 'latitude must be a number between -90 and 90' };
      }
      fields.latitude = lat;
    }
  }

  if (body.longitude !== undefined && body.longitude !== null) {
    if (body.longitude === '') {
      fields.longitude = null;
    } else {
      const lon = Number(body.longitude);
      if (!Number.isFinite(lon) || lon < -180 || lon > 180) {
        return { error: 'longitude must be a number between -180 and 180' };
      }
      fields.longitude = lon;
    }
  }

  let effectiveRegistration = currentRegistrationRequired;
  if (body.registration_required !== undefined) {
    let val = body.registration_required;
    if (val === 'true') val = true;
    else if (val === 'false') val = false;
    if (typeof val !== 'boolean') {
      return { error: 'registration_required must be a boolean' };
    }
    fields.registration_required = val;
    effectiveRegistration = val;
  }

  if (body.max_participants !== undefined && body.max_participants !== null) {
    const max = Number(body.max_participants);
    if (!Number.isInteger(max) || max <= 0) {
      return { error: 'max_participants must be a positive integer' };
    }
    if (effectiveRegistration) {
      fields.max_participants = max;
    } else {
      console.warn(
        '[eventposts] max_participants ignored: registration_required is false'
      );
    }
  }

  return { fields };
}

module.exports = { extractEventGeoFields };
