//! flash.utils.ByteArray object for the AVM1 Stage3D bridge.

use crate::avm1::object::NativeObject;
use crate::avm1::parameters::ParametersExt;
use crate::avm1::property_decl::{DeclContext, PropertyOrder, StaticDeclarations, SystemClass};
use crate::avm1::{Activation, Error, Object, Value};
use crate::avm2::bytearray::{ByteArrayError, ByteArrayStorage, Endian};
use crate::avm2::object::ByteArrayObject;
use crate::string::AvmString;

const PROTO_DECLS: StaticDeclarations = declare_static_properties! {
    "length" => property(length, set_length);
    "position" => property(position, set_position);
    "endian" => property(endian, set_endian);
    "readBytes" => method(read_bytes);
    "readBoolean" => method(read_boolean);
    "readByte" => method(read_byte);
    "readUnsignedByte" => method(read_unsigned_byte);
    "readShort" => method(read_short);
    "readUnsignedShort" => method(read_unsigned_short);
    "readInt" => method(read_int);
    "readUnsignedInt" => method(read_unsigned_int);
    "readFloat" => method(read_float);
    "readDouble" => method(read_double);
    "writeBytes" => method(write_bytes);
    "writeByte" => method(write_byte);
    "writeShort" => method(write_short);
    "writeInt" => method(write_int);
    "writeUnsignedInt" => method(write_unsigned_int);
    "writeFloat" => method(write_float);
    "writeDouble" => method(write_double);
};

pub fn create_class<'gc>(
    context: &mut DeclContext<'_, 'gc>,
    super_proto: Object<'gc>,
) -> SystemClass<'gc> {
    let class = context.native_class(
        constructor,
        None,
        super_proto,
        PropertyOrder::PrototypeFirst,
    );
    context.define_properties_on(class.proto, PROTO_DECLS(context));
    class
}

fn constructor<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let storage = ByteArrayStorage::new(activation.context);
    let byte_array = ByteArrayObject::from_storage(activation.context, storage);
    this.set_native(
        activation.context.gc_context,
        NativeObject::ByteArray(byte_array),
    );
    Ok(this.into())
}

fn byte_array<'gc>(this: Object<'gc>) -> Option<ByteArrayObject<'gc>> {
    if let NativeObject::ByteArray(byte_array) = this.native() {
        Some(byte_array)
    } else {
        None
    }
}

fn throw_error<'gc>(activation: &mut Activation<'_, 'gc>, message: &str) -> Error<'gc> {
    Error::ThrownValue(AvmString::new_utf8(activation.gc(), message).into())
}

fn write<'gc>(
    activation: &mut Activation<'_, 'gc>,
    result: Result<(), ByteArrayError>,
) -> Result<Value<'gc>, Error<'gc>> {
    result.map_err(|_| throw_error(activation, "ByteArray write out of range"))?;
    Ok(Value::Undefined)
}

fn read<'gc, T: Into<Value<'gc>>>(
    activation: &mut Activation<'_, 'gc>,
    result: Result<T, ByteArrayError>,
) -> Result<Value<'gc>, Error<'gc>> {
    result
        .map(Into::into)
        .map_err(|_| throw_error(activation, "ByteArray read out of range"))
}

fn length<'gc>(
    _activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    Ok(byte_array(this)
        .map(|byte_array| byte_array.storage().len() as f64)
        .unwrap_or(0.0)
        .into())
}

fn set_length<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    if let Some(byte_array) = byte_array(this) {
        let length = args.get_value(0).coerce_to_u32(activation)?;
        byte_array.storage_mut().set_length(length as usize);
    }
    Ok(Value::Undefined)
}

fn position<'gc>(
    _activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    Ok(byte_array(this)
        .map(|byte_array| byte_array.storage().position() as f64)
        .unwrap_or(0.0)
        .into())
}

fn set_position<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    if let Some(byte_array) = byte_array(this) {
        let position = args.get_value(0).coerce_to_u32(activation)?;
        byte_array.storage().set_position(position as usize);
    }
    Ok(Value::Undefined)
}

fn endian<'gc>(
    _activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let value = byte_array(this).map_or("bigEndian", |byte_array| {
        match byte_array.storage().endian() {
            Endian::Big => "bigEndian",
            Endian::Little => "littleEndian",
        }
    });
    Ok(AvmString::new_utf8(_activation.gc(), value).into())
}

fn set_endian<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    if let Some(byte_array) = byte_array(this) {
        let value = args.get_value(0).coerce_to_string(activation)?;
        let endian = if value.as_wstr() == b"bigEndian" {
            Endian::Big
        } else if value.as_wstr() == b"littleEndian" {
            Endian::Little
        } else {
            return Err(throw_error(activation, "Invalid ByteArray endian"));
        };
        byte_array.storage_mut().set_endian(endian);
    }
    Ok(Value::Undefined)
}

fn read_bytes<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(source) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    let destination_object = args.get_object(activation, 0)?;
    let Some(destination) = byte_array(destination_object) else {
        return Err(throw_error(activation, "Parameter must be a ByteArray"));
    };
    let offset = args.get_i32(activation, 1)?;
    let length = args.get_i32(activation, 2)?;
    if offset < 0 || length < 0 {
        return Err(throw_error(activation, "Invalid ByteArray range"));
    }

    let amount = if length == 0 {
        source.storage().bytes_available()
    } else {
        length as usize
    };
    let bytes = source
        .storage()
        .read_bytes(amount)
        .map_err(|_| throw_error(activation, "ByteArray read out of range"))?
        .to_vec();
    destination
        .storage_mut()
        .write_at(&bytes, offset as usize)
        .map_err(|_| throw_error(activation, "ByteArray write out of range"))?;
    Ok(Value::Undefined)
}

fn read_boolean<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    read(activation, byte_array.storage().read_boolean())
}

fn read_byte<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    read(activation, byte_array.storage().read_byte())
}

fn read_unsigned_byte<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    read(activation, byte_array.storage().read_unsigned_byte())
}

fn read_short<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    read(activation, byte_array.storage().read_short())
}

fn read_unsigned_short<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    read(activation, byte_array.storage().read_unsigned_short())
}

fn read_int<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    read(activation, byte_array.storage().read_int())
}

fn read_unsigned_int<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    read(activation, byte_array.storage().read_unsigned_int())
}

fn read_float<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    read(activation, byte_array.storage().read_float())
}

fn read_double<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    _args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    read(activation, byte_array.storage().read_double())
}

fn write_bytes<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(destination) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    let source_object = args.get_object(activation, 0)?;
    let Some(source) = byte_array(source_object) else {
        return Err(throw_error(activation, "Parameter must be a ByteArray"));
    };
    let offset = args.get_i32(activation, 1)?;
    let length = args.get_i32(activation, 2)?;
    if offset < 0 || length < 0 {
        return Err(throw_error(activation, "Invalid ByteArray range"));
    }

    let source = source.storage();
    let offset = offset as usize;
    let length = if length == 0 {
        source.len().saturating_sub(offset)
    } else {
        length as usize
    };
    let bytes = source
        .read_at(length, offset)
        .map_err(|_| throw_error(activation, "ByteArray read out of range"))?
        .to_vec();
    drop(source);
    write(activation, destination.storage_mut().write_bytes(&bytes))
}

fn write_byte<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    let value = args.get_value(0).coerce_to_i32(activation)? as i8 as u8;
    write(activation, byte_array.storage_mut().write_bytes(&[value]))
}

fn write_short<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    let value = args.get_value(0).coerce_to_i32(activation)? as i16;
    write(activation, byte_array.storage_mut().write_short(value))
}

fn write_int<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    let value = args.get_value(0).coerce_to_i32(activation)?;
    write(activation, byte_array.storage_mut().write_int(value))
}

fn write_unsigned_int<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    let value = args.get_value(0).coerce_to_u32(activation)?;
    write(
        activation,
        byte_array.storage_mut().write_unsigned_int(value),
    )
}

fn write_float<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    let value = args.get_value(0).coerce_to_f64(activation)? as f32;
    write(activation, byte_array.storage_mut().write_float(value))
}

fn write_double<'gc>(
    activation: &mut Activation<'_, 'gc>,
    this: Object<'gc>,
    args: &[Value<'gc>],
) -> Result<Value<'gc>, Error<'gc>> {
    let Some(byte_array) = byte_array(this) else {
        return Ok(Value::Undefined);
    };
    let value = args.get_value(0).coerce_to_f64(activation)?;
    write(activation, byte_array.storage_mut().write_double(value))
}
